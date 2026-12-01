import { readdirSync, readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import ts from 'typescript';

export function typescriptFiles(directory: string): string[] {
  return readdirSync(directory, { withFileTypes: true }).flatMap((entry) => entry.isDirectory()
    ? typescriptFiles(join(directory, entry.name)) : entry.name.endsWith('.ts') ? [resolve(directory, entry.name)] : []);
}

function source(file: string) {
  return ts.createSourceFile(file, readFileSync(file, 'utf8'), ts.ScriptTarget.Latest, true);
}

function visit(node: ts.Node, action: (node: ts.Node) => void) {
  action(node); ts.forEachChild(node, (child) => visit(child, action));
}

export function functionSizes(files: string[]) {
  const sizes: Array<{ file: string; name: string; lines: number; }> = [];
  for (const file of files) {
    const parsed = source(file);
    visit(parsed, (node) => {
      if (!ts.isFunctionLike(node) || !('body' in node) || !node.body) return;
      const start = parsed.getLineAndCharacterOfPosition(node.getStart(parsed)).line;
      const end = parsed.getLineAndCharacterOfPosition(node.end).line;
      sizes.push({ file, name: node.name?.getText(parsed) ?? `callback:${start + 1}`, lines: end - start + 1 });
    });
  }
  return sizes.sort((a, b) => b.lines - a.lines);
}

export function unreachableFiles(files: string[], entry: string) {
  const seen = new Set<string>();
  function follow(file: string) {
    if (seen.has(file)) return;
    seen.add(file);
    for (const node of source(file).statements) {
      if (!(ts.isImportDeclaration(node) || ts.isExportDeclaration(node)) || !node.moduleSpecifier
        || !ts.isStringLiteral(node.moduleSpecifier)) continue;
      if (!node.moduleSpecifier.text.startsWith('.')) continue;
      follow(resolve(dirname(file), node.moduleSpecifier.text.replace(/\.js$/, '.ts')));
    }
  }
  follow(resolve(entry));
  return files.filter((file) => !seen.has(file));
}

function symbolFor(checker: ts.TypeChecker, node: ts.Identifier) {
  const symbol = checker.getSymbolAtLocation(node);
  return symbol && symbol.flags & ts.SymbolFlags.Alias ? checker.getAliasedSymbol(symbol) : symbol;
}

function isExported(node: ts.Node) {
  return ts.canHaveModifiers(node) && ts.getModifiers(node)?.some((item) => item.kind === ts.SyntaxKind.ExportKeyword);
}

function exportedNames(parsed: ts.SourceFile) {
  return parsed.statements.flatMap((node) => {
    if (!isExported(node)) return [];
    if (ts.isVariableStatement(node)) return node.declarationList.declarations
      .flatMap((item) => ts.isIdentifier(item.name) ? [item.name] : []);
    if ('name' in node && node.name && ts.isIdentifier(node.name as ts.Node)) return [node.name as ts.Identifier];
    return [];
  });
}

export function unusedExports(files: string[], tests: string[]) {
  const config = ts.readConfigFile('tsconfig.json', ts.sys.readFile);
  const options = ts.parseJsonConfigFileContent(config.config, ts.sys, process.cwd()).options;
  const program = ts.createProgram([...files, ...tests], { ...options, rootDir: process.cwd(), noEmit: true });
  const checker = program.getTypeChecker();
  const references = new Map<ts.Symbol, number>();
  for (const parsed of program.getSourceFiles().filter((file) => files.includes(file.fileName) || tests.includes(file.fileName))) {
    visit(parsed, (node) => {
      if (!ts.isIdentifier(node)) return;
      const symbol = symbolFor(checker, node);
      if (symbol) references.set(symbol, (references.get(symbol) ?? 0) + 1);
    });
  }
  return files.flatMap((file) => exportedNames(program.getSourceFile(file)!).filter((name) =>
    (references.get(symbolFor(checker, name)!) ?? 0) < 2).map((name) => `${file}: ${name.text}`));
}

function importViolatesLayer(file: string, node: ts.ImportDeclaration) {
  if (!ts.isStringLiteral(node.moduleSpecifier)) return false;
  const dependency = node.moduleSpecifier.text;
  if (file.endsWith('.controller.ts')) return /repository|\/db\.js/.test(dependency);
  if (file.endsWith('.service.ts')) return /fastify|better-sqlite3|\/db\.js|@nestjs\/(?:core|platform)/.test(dependency);
  if (file.endsWith('.repository.ts')) return /fastify|\/[^/]*\.service|mapper|shared\/errors/.test(dependency);
  return false;
}

function invalidNode(file: string, node: ts.Node) {
  if (node.kind === ts.SyntaxKind.AnyKeyword) return 'explicit any';
  if (ts.isImportDeclaration(node) && importViolatesLayer(file, node)) return 'layer dependency';
  if (ts.isNewExpression(node) && /(?:Repository|Service|Planner)$/.test(node.expression.getText())
    && (!/Planner$/.test(node.expression.getText()) || !file.endsWith('/planner.module.ts')))
    return 'manual service or repository construction';
  if (ts.isCallExpression(node) && ts.isPropertyAccessExpression(node.expression)
    && node.expression.name.text === 'prepare' && node.arguments.some(ts.isTemplateExpression)) return 'dynamic SQL';
  if (ts.isCallExpression(node) && ts.isPropertyAccessExpression(node.expression)
    && ['prepare', 'exec'].includes(node.expression.name.text) && file.endsWith('.service.ts')) return 'SQL inside service';
  if (ts.isPropertyAccessExpression(node) && node.getText() === 'process.env'
    && !file.endsWith('/config.ts')) return 'environment read outside config';
  return undefined;
}

export function layerViolations(files: string[]) {
  return files.flatMap((file) => {
    const violations: string[] = [];
    visit(source(file), (node) => {
      const violation = invalidNode(file, node);
      if (violation) violations.push(`${file}: ${violation}`);
    });
    return violations;
  });
}
