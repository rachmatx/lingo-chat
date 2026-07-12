# Lingo Chat

Lingo Chat is an AI-powered language learning application designed to facilitate English language practice and IELTS preparation through interactive, context-aware conversations using Google Gemini AI.

---

## Features Overview

- **Intelligent Chat Interface**: Engage in natural conversations with various AI personalities, including a Friendly Tutor, an IELTS Examiner, and a Storyteller.
- **Custom AI Personalities**: Users can define and create their own custom AI personas by supplying a specific System Prompt. This enables highly tailored learning and roleplay scenarios.
- **Automated Grammar Correction**: The application analyzes user inputs and provides real-time grammatical and vocabulary corrections, including detailed explanations of the mistakes.
- **Streak Tracking and Gamification**: Tracks daily learning consistency and rewards users with experience points (XP) to maintain engagement.
- **Speech-to-Text (STT) Integration**: Supports real-time microphone input for speaking practice, optimized for both mobile devices and web browsers (Chrome).
- **Custom API Configuration**: Users have the flexibility to utilize the application's default secure backend or inject their own Custom API Key and Custom Endpoint via the local application settings.
- **Secure Authentication**: Implements Google OAuth login via Supabase Auth for seamless and secure user onboarding.
- **Dynamic Theming**: Supports Light, Dark, and System-aware UI themes.

---

## Architecture & Technology Stack

The application follows a modern client-server architecture utilizing a Flutter frontend and a serverless Supabase backend.

| Layer                  | Technology              | Description                                                                 |
| ---------------------- | ----------------------- | --------------------------------------------------------------------------- |
| **Frontend Framework** | Flutter (Dart)          | Cross-platform application supporting Android, iOS, and Web.                |
| **State Management**   | Riverpod                | Robust and scalable state management for application logic.                 |
| **Routing**            | go_router               | Declarative routing for Flutter applications.                               |
| **Authentication**     | Supabase Auth           | Handles user identities and Google OAuth integration.                       |
| **Database**           | Supabase PostgreSQL     | Relational database secured with Row-Level Security (RLS) policies.         |
| **Backend Compute**    | Supabase Edge Functions | Deno-based serverless functions acting as a secure proxy to the Gemini API. |
| **AI Integration**     | Google Gemini 2.5 Flash | The core language model handling conversational AI and language correction. |
| **Local Storage**      | SharedPreferences       | Securely stores user preferences and custom API keys locally on the device. |

---

## Project Structure

```text
lib/
├── app.dart                    # Application root and theme configuration
├── main.dart                   # Application entry point
├── core/
│   ├── config/                 # Supabase configuration and environment variables
│   ├── router/                 # Navigation routing implementation
│   ├── settings/               # Local settings controller (Custom API keys)
│   ├── theme/                  # Theming engine and token definitions
│   └── utils/                  # Shared utility functions
├── data/
│   ├── models/                 # Data entities (ChatSession, Message, Personality)
│   ├── repositories/           # Data access layers (AuthRepository, ChatRepository)
│   └── providers.dart          # Dependency injection setup
├── features/
│   ├── auth/                   # Authentication logic and UI
│   ├── chat/                   # Messaging interface, Speech-to-Text, and AI interactions
│   ├── correction/             # Real-time grammar correction displays
│   ├── home/                   # Dashboard and personality selection
│   ├── profile/                # User profile and custom API configurations
│   ├── streak/                 # Activity tracking logic
│   └── theme/                  # Theme toggling functionality
└── shared/
    └── widgets/                # Reusable UI components

supabase/
├── functions/
│   ├── chat/                   # Edge Function: Secure AI proxy and prompt engineering
│   ├── practice/               # Edge Function: Dedicated IELTS practice logic
│   └── transcribe/             # Edge Function: Audio processing (Phase 2)
└── migrations/                 # PostgreSQL schema definitions and RLS policies
```

---

## Security Model and API Key Handling

Lingo Chat employs a robust security model to protect sensitive credentials, specifically the Google Gemini API key. The application supports two modes of operation:

1. **Server-Side Execution (Default & Recommended)**
   The Flutter client does not contain the Gemini API key. Instead, requests are sent to a Supabase Edge Function authenticated via a JWT token. The Edge Function securely retrieves the API key from the Supabase environment secrets and forwards the request to Google.

2. **Client-Side Custom Execution (Advanced Users)**
   Users can configure their own Custom API Key and Custom Endpoint URL via the application's Profile Settings. These credentials are saved purely locally using `SharedPreferences` and are dynamically injected into the request payload. The Edge Function respects these custom parameters if provided, allowing users to connect to self-hosted models or alternative AI providers.

---

## Setup and Installation

### 1. Repository Initialization

```bash
git clone https://github.com/rachmatx/lingo-chat.git
cd lingo_chat
flutter pub get
```

### 2. Environment Configuration

Create a `.env` file in the root of the project to define your Supabase connection parameters:

```env
SUPABASE_URL=https://<your-project-id>.supabase.co
SUPABASE_ANON_KEY=<your-supabase-anon-key>
```

_Note: Do not include your Gemini API key in this client-facing file._

### 3. Backend Deployment (Supabase)

#### Database Schema

Deploy the database schema, tables, and Row-Level Security (RLS) policies to your Supabase project:

```bash
supabase db push
```

#### Edge Functions Secrets

Inject your Google Gemini API key into the Supabase project secrets:

```bash
supabase secrets set GEMINI_API_KEY=<your-gemini-api-key>
```

#### Deploy Edge Functions

Deploy the serverless functions to handle AI requests:

```bash
supabase functions deploy chat
supabase functions deploy transcribe
supabase functions deploy practice
```

### 4. Running the Application

Execute the application on your desired platform:

```bash
# For Mobile (Android/iOS)
flutter run

# For Web (Google Chrome)
flutter run -d chrome
```

---

## Local Development and Testing

To test the Edge Functions locally before deploying them to production:

```bash
# 1. Initialize the local Supabase instance
supabase start

# 2. Define the local environment variables for Edge Functions
echo "GEMINI_API_KEY=<your-key>" >> supabase/.env.local

# 3. Serve the Edge Functions locally
supabase functions serve --env-file supabase/.env.local
```

Once the local server is running, update your `.env` file in the Flutter project to point to your local Supabase instance.

---

## License

This project is licensed under the MIT License. See the LICENSE file for details.
