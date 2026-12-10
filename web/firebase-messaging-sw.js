// firebase-messaging-sw.js

importScripts(
  "https://www.gstatic.com/firebasejs/9.6.11/firebase-app-compat.js",
);
importScripts(
  "https://www.gstatic.com/firebasejs/9.6.11/firebase-messaging-compat.js",
);

firebase.initializeApp({
    apiKey: "AIzaSyA2TwbXwKTvAX95_argKWCMxu-jGdj3NZ0",
    authDomain: "aflaosi.firebaseapp.com",
    databaseURL:
        "https://aflaosi-default-rtdb.europe-west1.firebasedatabase.app",
    projectId: "aflaosi",
    storageBucket: "aflaosi.appspot.com",
    messagingSenderId: "455809497036",
    appId: "1:455809497036:web:e9f8bea265dedcc0678f69",
    measurementId: "G-Y8ELZN19EM",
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
