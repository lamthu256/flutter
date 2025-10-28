# 🧱 Project 1: Personal Profile App

## 🎯 Goal

Learn how to build a **basic layout** and **responsive UI** in Flutter. This project helps you practice working with common Flutter widgets like `Column`, `Card`, and `ListTile`, and also understand how to implement **Dark Mode** and responsive design.

## 📝 Description

The **Personal Profile App** displays your personal information, including:

- 👤 Profile picture
- 💼 Name, job title, and short bio
- 🧠 List of skills
- 🔗 Social links (GitHub, LinkedIn, Email)

The app supports both **Light Mode** and **Dark Mode**, adapting automatically to your selection.  
It also has a **responsive layout**, making it look great on both mobile phones and tablets.

## 🌗 UI Preview

| Light Mode                                              | Dark Mode                                             |
| ------------------------------------------------------- | ----------------------------------------------------- |
| ![Light Mode Screenshot](assets/screens/light_mode.png) | ![Dark Mode Screenshot](assets/screens/dark_mode.png) |

## ⚙️ Technical Requirements

- **Widgets used:**
    - `Column`, `ListTile`, `CircleAvatar`, `Card`
- **Features:**
    - Responsive layout with `LayoutBuilder`
    - Dark mode toggle using `Switch`
- **Optional extensions:**
    - Add “Projects” or “About Me” sections
    - Include a button to open email or portfolio links

## 💻 How to Run

1. **Clone the project**

   ```bash
   git clone https://github.com/lamthu256/personal-profile-app
   cd personal_profile_app
   ```

2. **Run the app**
   ```bash
   flutter pub get
   flutter run
   ```

## 📱 App Structure

```
lib/
 ├── main.dart          # Main app file
assets/
 ├── avatar.png        # Your profile picture
 └── screens/           # Screenshots for README
     ├── light_mode.png
     └── dark_mode.png
```

## 🧩 Key Features

| Feature            | Description                               |
| ------------------ | ----------------------------------------- |
| 👤 Profile Section | Display your name, photo, and bio         |
| 🧠 Skills List     | List of skills using `ListTile`           |
| 🔗 Social Links    | LinkedIn, GitHub, Email in `Card` widgets |
| 🌗 Dark Mode       | Toggle between light and dark theme       |
| 📱 Responsive      | Adapts for mobile and tablet screens      |

## 🧑‍💻 Author

**Trần Thị Lâm Thư**
