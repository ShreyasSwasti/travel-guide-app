# 🌍 TravelEase – AI-Powered Travel Guide

**Plan smarter. Travel farther. Explore better.**

TravelEase is an AI-powered travel planning application designed to make trip planning simple, personalized, and convenient. It helps users discover destinations, create personalized itineraries, manage trips, and explore places through interactive maps.

## ✨ Features

- 🤖 **AI-Powered Trip Planning** – Generate personalized travel plans based on your preferences.
- 🗺️ **Interactive Maps** – Explore destinations and discover places with map integration.
- 📅 **Custom Itineraries** – Organize your travel activities and daily schedules.
- 🔐 **User Authentication** – Secure user registration and login.
- ❤️ **Saved Trips** – Save and manage your favorite travel plans.
- 👤 **User Profiles** – Manage your personal travel information.
- 📱 **Responsive Design** – Enjoy a smooth experience across desktop and mobile devices.

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| React 19 | Frontend development |
| TypeScript | Type-safe development |
| Vite | Development and build tooling |
| Tailwind CSS 4 | Styling |
| Supabase | Backend and authentication |
| TanStack Router | Application routing |
| TanStack Query | Data fetching and state management |
| Mapbox | Interactive maps |

## 🚀 Getting Started

Follow these steps to run TravelEase locally.

### 1. Clone the Repository

```bash
git clone https://github.com/ShreyasSwasti/travel-guide-app.git
```

### 2. Navigate to the Project

```bash
cd travel-guide-app
```

### 3. Install Dependencies

```bash
npm install --legacy-peer-deps
```

### 4. Configure Environment Variables

Create a `.env` file in the root directory and add the environment variables required by your project.

Example:

```env
VITE_SUPABASE_URL=your_supabase_url
VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
VITE_MAPBOX_ACCESS_TOKEN=your_mapbox_token
```

Use the exact variable names expected by your source code. Never commit private API keys or secret credentials.

### 5. Start the Development Server

```bash
npm run dev
```

Open the local URL displayed in your terminal.

## 📁 Project Structure

```text
travel-guide-app/
│
├── public/              # Static assets
├── src/                 # Application source code
│   ├── components/      # Reusable UI components
│   ├── routes/          # Application routes
│   ├── integrations/    # External service integrations
│   └── ...
│
├── package.json         # Project dependencies and scripts
├── vite.config.ts       # Vite configuration
├── tsconfig.json        # TypeScript configuration
└── README.md            # Project documentation
```

*Note: The structure above is illustrative; actual folders may vary.*

## 🎯 Project Goals

- Make travel planning easier and faster.
- Provide personalized travel recommendations.
- Help users organize trips efficiently.
- Improve destination discovery through interactive maps.
- Create a user-friendly travel planning experience.

## 🤝 Contributing

Contributions are welcome!

1. Fork this repository.
2. Create a new branch:

   ```bash
   git checkout -b feature/your-feature-name
   ```

3. Make your changes.
4. Commit your changes:

   ```bash
   git add .
   git commit -m "Add: your feature description"
   ```

5. Push your branch:

   ```bash
   git push origin feature/your-feature-name
   ```

6. Open a Pull Request.

## 🔮 Future Improvements

- Travel budget estimation and expense tracking.
- Weather information for destinations.
- Hotel and restaurant recommendations.
- Offline access to saved itineraries.
- Collaborative trip planning.
- Advanced AI-based destination recommendations.

## 📄 License

This project is open source. Add a LICENSE file to specify the terms under which others may use and contribute to this project.

---

**Made with ❤️ for travelers and explorers.**

⭐ If you like this project, consider giving it a star on GitHub!

**Repository:** https://github.com/ShreyasSwasti/travel-guide-app
