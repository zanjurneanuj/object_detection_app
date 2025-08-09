# 📱 YOLOv8 Object Detection Mobile App

A Flutter mobile application integrated with a YOLOv8-powered Flask API for real-time object detection.
Supports authentication, image capture/upload, and displays detection results (object name + confidence).

---

## 🚀 Features

- 🔐 **Authentication** – Simple login with hardcoded credentials (email:-test@example.com , password:- 123456)
- 📷 **Image Input** – Capture via camera or select from gallery
- 🔍 **Object Detection** – Sends image to YOLOv8 backend for analysis
- 📊 **Results Display** – Shows detected objects with confidence scores
- ⚡ **Responsive UI** – Works on Android emulator and real devices

---

## 🛠 Tech Stack

### **Frontend**
- Flutter (Dart)
- `image_picker` for camera/gallery
- `dio` for HTTP requests


### **Backend**
- Flask (Python)
- Ultralytics YOLOv8
- Accepts `multipart/form-data` image uploads or JSON image URLs
- 
 ## *** Backend Repository ***

● YOLOv8 Flask API: https://github.com/PlanetDestroyyer/assis
---

## 📦 Dependencies

### **Flutter**
```bash
flutter pub add dio
flutter pub add image_picker


