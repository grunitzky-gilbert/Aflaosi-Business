// firebase-messaging-sw.js

importScripts(
  "https://www.gstatic.com/firebasejs/9.6.11/firebase-app-compat.js",
);
importScripts(
  "https://www.gstatic.com/firebasejs/9.6.11/firebase-messaging-compat.js",
);

firebase.initializeApp({
    apiKey: "",
    authDomain: "",
    databaseURL:
        "",
    projectId: "",
    storageBucket: "",
    messagingSenderId: "",
    appId: "",
    measurementId: "",
});

// Get messaging instance
const messaging = firebase.messaging();

// Background messages
messaging.onBackgroundMessage((payload) => {
  console.log("Received background message ", payload);

  self.registration.showNotification(payload.notification.title, {
    body: payload.notification.body,
    icon: "/icons/Icon-192.png", // optional
  });
});
