// web/firebase-messaging-sw.js

importScripts('https://www.gstatic.com/firebasejs/9.23.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.23.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyDv3Yz6SnAPQPzQ1SNED_CKrZ1b2m3ePW0",
  authDomain: "bonwazadiler-5337b.firebaseapp.com",
  projectId: "bonwazadiler-5337b",
  storageBucket: "bonwazadiler-5337b.appspot.com",
  messagingSenderId: "189601085090",
  appId: "1:189601085090:web:a4e1e0426434e97b9709fb",
  measurementId: "G-PVKP1HWWYL"
});

const messaging = firebase.messaging();
