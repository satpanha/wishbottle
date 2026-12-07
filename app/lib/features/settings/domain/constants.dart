const defaultReminderHour = 20;
const defaultReminderMinute = 0;
const hoursPerDay = 24;
const minutesPerHour = 60;
const reminderNotificationId = 1;
const reminderChannelId = 'daily_reminder';
const reminderChannelName = 'Daily reminder';
const reminderStorageKey = 'daily_reminder';
const reminderTitle = 'Your bottle is waiting';
const reminderBody = 'One small step today is enough.';
const reminderDenied =
    'Notification permission was denied. Enable it in device settings to use reminders.';
const reminderError = 'Unable to update your reminder. Please try again.';
const reminderUnavailable = 'Reminders are available on Android and iOS.';
const reminderCleanupRetryDelay = Duration(seconds: 15);
