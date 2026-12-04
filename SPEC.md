# Wish Bottle: Spec

## 1. Product in one paragraph
A user sets a **Vision** (a goal) in free text. AI checks whether it is realistic by the target date and generates a plan of **Missions → Tasks → Activities**. The user can edit everything. Each Vision has one **Bottle**. Every completed **Activity** drops one ball into the bottle, gives XP, grows a daily streak, and opens a short kind reflection moment. The app is for people who feel lost or useless, so the tone is warm and encouraging, never guilt-based. A full bottle can be shared as an achievement. If the user falls behind, AI re-plans the remaining work without punishing them.

## 2. Naming and hierarchy
```
User
 └─ Vision      (= goal, owns exactly one Bottle, user can have many)
     └─ Mission (= a phase of the plan, e.g. one week)
         └─ Task (= one day's work, has a dueDate)
             └─ Activity (= smallest action, 5-30 min, drops one ball)
```

## 3. Scope
**P0 (the core loop, build first):** register/login, create vision, AI plan (mock first), edit plan, complete activity → ball drop + XP + streak + level, reflection prompt, multiple bottles, profile with XP/level/streak.
**P1 (after P0 works):** badges, missed-day re-plan, Claude-powered planner, daily reminder notification, share full bottle.
**Out of scope for v1:** friends, leaderboard, payments, web admin, push notifications from server, undoing a completed activity.

## 4. Game rules (implement exactly)
- **XP:** +10 per completed activity. +20 bonus when that completion finishes its task (all activities of the task done). +100 bonus when that completion makes the bottle full.
- **Level:** `level = floor(xp / 100) + 1`. `xpIntoLevel = xp % 100`. `xpForNextLevel = 100`.
- **Streak:** a day counts when at least one activity was completed that day in the user's timezone (default `Asia/Phnom_Penh`). On completing an activity: if `lastActiveDate` is today, change nothing; if it is yesterday, `currentStreak += 1`; otherwise `currentStreak = 1`. Update `longestStreak` and set `lastActiveDate` to today.
- **Bottle:** `capacity` = total number of activities in the vision right now. `balls` = number of completed activities. `isFull` = `capacity > 0 && balls >= capacity`. When a vision first becomes full, set `status = 'completed'` and `completedAt`.
- **Task completion:** a task's `completedAt` is set automatically when all its activities are completed.
- **Plan edits:** after any create or delete of an activity, task or mission, recompute from the remaining activities. A task is completed (`completedAt` set) only when it has at least one activity and all of them are completed, otherwise `completedAt` is cleared. A vision that becomes full, by completion OR by deleting its incomplete work, becomes `completed` with `completedAt` and stays completed (v1: it is not reopened when activities are added, and its +100 bonus is never awarded again). Plan edits never award XP, badges or streak changes.
- **Overdue:** a task is overdue when `dueDate < today` and it still has incomplete activities. `overdueTaskCount` is returned on the vision.
- **Re-plan:** keeps every completed activity. Fully incomplete tasks are deleted (and now-empty missions). A partially completed task keeps its completed activities; its incomplete activities are replaced by the new plan, and the task is then recomputed under "Plan edits" (so it can become completed). Only one re-plan per vision may run at a time. If the plan, progress, target date or the user's local date changed while the planner was running, the re-plan is rejected with 409 and nothing is saved. The planner receives a bounded summary of completed work (at most 30 titles and 4,000 characters in total, the rest as a count), and generates a fresh plan for the remaining work from today to the target date. If the target date is less than 3 days away, move the target date to today + 7 days. A re-plan awards no XP or badges and never reduces the streak; missed days never reduce it.
- **Badges** (code → title): `first_ball` "First Ball", `streak_3` "3-Day Streak", `streak_7` "7-Day Streak", `bottle_full` "Bottle Full", `level_5` "Level 5", `reflector` "Reflector" (5 reflections written). Each badge is earned once.
- **Reflection:** every completion response includes an `encouragement` message and a `reflectionPrompt`. Writing a reflection is optional and skippable. Server-side lists (pick randomly):
  - Encouragement: "You showed up. That counts.", "One small step is still a step.", "You did something real today.", "Proud of you for starting.", "Progress, not perfection."
  - Prompts: "What did you just prove to yourself?", "How do you feel right now, compared to before you started?", "What made this step possible today?", "What is one kind thing you can say to yourself?", "What would you tell a friend who just did this?"

## 5. Data model (SQLite, all ids are UUID strings)
```
users        id, email UNIQUE, password_hash, name, timezone DEFAULT 'Asia/Phnom_Penh',
             xp DEFAULT 0, level DEFAULT 1, current_streak DEFAULT 0, longest_streak DEFAULT 0,
             last_active_date NULL, created_at
visions      id, user_id, title, description, target_date, status ('active'|'completed'|'archived'),
             feasibility_score (0-100), feasibility_note, suggested_target_date NULL,
             bottle_color, completed_at NULL, created_at
missions     id, vision_id, title, description, position, start_date, end_date
tasks        id, mission_id, title, description, position, due_date, completed_at NULL
activities   id, task_id, title, estimated_minutes, position, completed_at NULL
reflections  id, user_id, activity_id, text, created_at
badges       user_id, code, earned_at   PRIMARY KEY (user_id, code)
```
Deleting a parent deletes its children (cascade).

## 6. API contract
Base: `http://localhost:3000`. JSON only. Auth: `Authorization: Bearer <jwt>` on everything except `/auth/*` and `/health`. Errors: `{ "error": { "code": "string", "message": "string" } }` with HTTP 400 (validation), 401, 404, 409.

### Types
```
User        { id, email, name, timezone, xp, level, xpIntoLevel, xpForNextLevel,
              currentStreak, longestStreak, lastActiveDate|null,
              badges: [{ code, title, earnedAt }] }
Activity    { id, taskId, title, estimatedMinutes, position, completedAt|null }
Task        { id, missionId, title, description, position, dueDate, completedAt|null, activities: Activity[] }
Mission     { id, visionId, title, description, position, startDate, endDate, tasks: Task[] }
Bottle      { color, capacity, balls, isFull }
VisionSummary { id, title, description, targetDate, status,
              feasibility: { score, note, suggestedTargetDate|null },
              bottle: Bottle, overdueTaskCount, createdAt }
Vision      VisionSummary + { missions: Mission[] }
```

### Endpoints
```
GET    /health                          -> { ok: true }
POST   /auth/register {email,password(min 8),name}   -> 201 { token, user }
POST   /auth/login    {email,password}               -> { token, user }
GET    /me                              -> User
PATCH  /me {name?, timezone?}           -> User

POST   /visions {title, description?, targetDate}    -> 201 Vision   (planner runs inside this call, plan is saved)
GET    /visions                         -> VisionSummary[]
GET    /visions/:id                     -> Vision
PATCH  /visions/:id {title?, description?, targetDate?, bottleColor?, status?} -> Vision
DELETE /visions/:id                     -> 204
POST   /visions/:id/replan              -> Vision
GET    /visions/:id/share               -> { text, balls, capacity, level, currentStreak }

PATCH  /missions/:id {title?, description?} -> Mission
DELETE /missions/:id                    -> 204
POST   /missions/:id/tasks {title, description?, dueDate} -> 201 Task
PATCH  /tasks/:id {title?, description?, dueDate?}        -> Task
DELETE /tasks/:id                       -> 204
POST   /tasks/:id/activities {title, estimatedMinutes?}   -> 201 Activity
PATCH  /activities/:id {title?, estimatedMinutes?}        -> Activity
DELETE /activities/:id                  -> 204

POST   /activities/:id/complete         -> CompleteResult
POST   /activities/:id/reflection {text(1-1000)} -> 201 { id }
GET    /today -> { date, completedToday, totalToday,
                   items: [{ activity: Activity, task: {id,title}, vision: {id,title,bottleColor} }] }
```
`/today` returns incomplete activities whose task `dueDate` is today or earlier, across all active visions, oldest first. `completedToday` counts activities completed on the user's local today across ALL of the user's visions, whatever their status, so filling a bottle never makes the day's progress drop. `totalToday = completedToday + items.length`.
Completing an already completed activity returns 409.

### CompleteResult
```
{ activity: Activity,
  xpGained: number,
  user: { xp, level, leveledUp: boolean, currentStreak, longestStreak },
  bottle: { visionId, balls, capacity, isFull, justFilled: boolean },
  taskCompleted: boolean,
  newBadges: [{ code, title }],
  encouragement: string,
  reflectionPrompt: string }
```

## 7. AI planner contract
Interface (TypeScript):
```
interface AiPlanner {
  generatePlan(input: PlanInput): Promise<Plan>
}
PlanInput { title, description, targetDate, today, timezone, completedSummary?: string[] }
Plan {
  feasibility: { score: number /*0-100*/, note: string, suggestedTargetDate: string|null },
  missions: [{ title, description, startDate, endDate,
      tasks: [{ title, description, dueDate,
          activities: [{ title, estimatedMinutes }] }] }]
}
```
Rules for any planner: 2 to 4 missions; each mission 3 to 7 tasks; each task 2 to 4 activities; at most 60 activities total; each activity 5 to 30 minutes; all dates between `today` and the target date (or suggested date); at most one task per day; warm, concrete, non-judgmental wording. `ClaudePlanner` must request JSON only, validate with zod, retry once on invalid output, then fall back to `MockPlanner`. `MockPlanner` must be deterministic and produce a valid plan from the title and dates alone.

## 8. Screens (Flutter)
1. **Login / Register**
2. **Home**: horizontal list of bottles (one per vision, ball count visible) and below it "Today" with today's activities, each with a check button. A streak and level chip at the top.
3. **Create Vision**: title, description, target date, then a loading state, then **Plan Review** (feasibility score + note, missions/tasks/activities, edit and delete, "Looks good").
4. **Vision Detail**: big bottle, progress, plan list, overdue banner with "Re-plan with AI", share button when full.
5. **Complete flow** (after tapping check): ball drops into the bottle (animation), XP toast, encouragement text, then a bottom sheet with the reflection prompt, a text field, "Save" and "Skip".
6. **Profile**: XP bar, level, current and longest streak, badge grid, reminder time setting, logout.
