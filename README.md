# 🚖 Rydio Fare Estimator — Flutter + FastAPI

A clean,fullstack fare estimation app built using **Flutter (frontend)** and **FastAPI (backend)** that calculates ride fare based on **distance** and **duration** with real-time API communication and proper validation.

This project demonstrates:
- REST API development
- Mobile backend integration
- Input validation & error handling
- Clean, minimal UI design

---

## ✨ Features

- 📏 Enter **distance in km**
- ⏱️ Enter **duration in minutes**
- 🧮 Real time fare calculation from backend
- 🚫 Input validation (negative, empty, extreme values)
- ⏳ Timeout handling for backend downtime
- 🎨 Minimal black & white premium UI
- 🌐 Full Flutter ↔ FastAPI API integration

---

## 🏗 Tech Stack

### Frontend
- Flutter
- Dart
- HTTP package

### Backend
- FastAPI
- Python
- Pydantic
- Uvicorn

---

## 🔢 Fare Calculation Logic

```text
BASE_FARE = 20
PER_KM = 7
PER_MIN = 1

Fare = 20 + (distance × 7) + (duration × 1)
