const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:3000');
const requestTimeout = Duration(seconds: 20);
const minimumPasswordLength = 8;
const maximumNameLength = 200;
const maximumEmailLength = 254;
const formWidth = 440.0;
const tokenStorageKey = 'wish_bottle_token';
