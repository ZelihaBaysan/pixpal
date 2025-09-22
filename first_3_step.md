# 1️⃣ Planning and Basic Setup (1 week)

### A. Define Requirements

* **User Stories**:

  1. User can register and login.
  2. User can create character (name, gender, hair, eyes, personality traits).
  3. User can chat with dummy chat.
  4. User can see character in dummy game screen.
  5. User can list products from dummy store.

* **Screen List**:

  * Login
  * Register
  * Home
  * Character Create
  * Chat
  * Game
  * Store

* **AI Parts (to be added later)**:

  * Chat model
  * Avatar generation
  * Pixel sprite generation

---

### B. Create Project Structure

```
/my-virtual-friend
│── /backend
│── /mobile
│── /ai
│── /docs
│── docker-compose.yml
│── README.md
```

* **Purpose:** Everything should be modular; AI services will work in `/ai` later.
* Plan to start PostgreSQL + backend + AI services with Docker Compose but postpone AI prototypes.

---

### C. Technology Stack

| Layer          | Technology                            | Reason                                           |
| --------------- | ------------------------------------ | ----------------------------------------------- |
| Backend         | Python + FastAPI                     | Fast, async support, easy testing with Swagger   |
| DB              | PostgreSQL + SQLAlchemy              | Powerful and open-source, easy embedding tables |
| Mobile          | Flutter                              | Single codebase for Android + iOS                    |
| Web (optional) | Next.js + React 18                   | Progressive Web App after MVP                 |
| AI              | LLaMA 3 8B, SDXL, Pixel LoRA         | Open source, commercial use free            |
| Deployment      | Docker + Docker Compose              | Compatible with local + production                       |
| Storage         | MinIO / AWS S3                       | For storing images                        |
| Auth            | JWT (PyJWT) + Flutter secure storage | Secure token management                          |

---

# 2️⃣ Backend Skeleton (FastAPI, 2 weeks)

### A. File Structure Suggestion

```
/backend
│── main.py                  # FastAPI entry point
│── requirements.txt
│── /app
│    │── __init__.py
│    │── config.py           # DB URL, secret key, env variables
│    │── database.py         # SQLAlchemy DB engine
│    │── models.py           # User, Character, GameState, Purchases
│    │── schemas.py          # Pydantic request/response
│    │── utils.py            # JWT helper, password hashing
│
│    /routers
│       │── auth.py          # register/login
│       │── characters.py    # CRUD, dummy data
│       │── chat.py          # dummy response
│       │── games.py         # dummy game state
│       │── store.py         # dummy product list
```

### B. Step by Step Backend Setup

1. **Create virtual environment:** `python -m venv venv` + `pip install fastapi uvicorn sqlalchemy psycopg2-binary pydantic python-jose passlib`

2. **DB connection:** SQLAlchemy engine + session in `database.py`.

3. **Model definitions:** `models.py` → User(id, username, email, hashed\_password), Character(id, user\_id, name, attributes), GameState, Purchases.

4. **Routers:**

   * `/auth/register` → user registration, password hash
   * `/auth/login` → generate JWT token
   * `/characters` → GET, POST, PUT (dummy data)
   * `/chat` → POST, dummy response "Hello!"
   * `/games` → GET dummy health bar + sprite URL
   * `/store` → GET dummy product list

5. **Swagger / Docs:** Test via `http://localhost:8000/docs`.

---

# 3️⃣ Mobile Application Skeleton (Flutter, 2 weeks)

### A. Screen Structure

```
/mobile
│── /lib
│    │── main.dart
│    │── /screens
│    │    │── login_screen.dart
│    │    │── register_screen.dart
│    │    │── home_screen.dart
│    │    │── character_create_screen.dart
│    │    │── chat_screen.dart
│    │    │── game_screen.dart
│    │    │── store_screen.dart
│    │── /models
│    │    │── user.dart
│    │    │── character.dart
│    │    │── game_state.dart
│    │── /services
│    │    │── api_service.dart
│    │── /providers
│    │    │── auth_provider.dart
│    │    │── character_provider.dart
│    pubspec.yaml
```

### B. Step by Step Mobile Setup

1. **Create Flutter project:** `flutter create my_virtual_friend`

2. **Add dependencies:** `dio` (HTTP), `flutter_riverpod` (state management), `flutter_secure_storage` (token storage)

3. **Screens:**
   * Login/Register → API calls to backend
   * Home → Character list + navigation
   * Character Create → Form + API call
   * Chat → Message list + dummy bot response
   * Game → Character sprite + health bar
   * Store → Product list + dummy purchase

4. **State Management:** Riverpod providers for auth, character, game state

5. **API Service:** Dio client with JWT token management

6. **Output:** User can login and navigate through dummy screens

---

# 4️⃣ AI Integration Start (Backend side)

### A. AI Service Structure

```
/ai
│── /chatbot
│    │── main.py              # LLaMA 3 8B chat service
│    │── requirements.txt
│    │── Dockerfile
│── /avatar
│    │── main.py              # Stable Diffusion avatar service
│    │── requirements.txt
│    │── Dockerfile
│── /pixel
│    │── main.py              # Pixel art sprite service
│    │── requirements.txt
│    │── Dockerfile
│── docker-compose.ai.yml
```

### B. Implementation Steps

1. **Chatbot Service:**
   * Load LLaMA 3 8B model
   * Character persona-based responses
   * FastAPI endpoint: `/chat`

2. **Avatar Service:**
   * Load Stable Diffusion XL
   * Generate character avatars + expressions
   * FastAPI endpoint: `/generate`

3. **Pixel Service:**
   * Load Pixel Art LoRA
   * Generate game sprites
   * FastAPI endpoint: `/generate`

4. **Backend Integration:**
   * Update AI client to call services
   * Update RQ tasks to use real AI

---

# 5️⃣ Production Preparation

### A. Security & Performance

1. **Environment Variables:** All secrets in `.env`
2. **JWT Security:** Strong secret, proper expiration
3. **CORS Configuration:** Production domains
4. **Database Optimization:** Indexes, connection pooling
5. **AI Model Optimization:** Quantization, caching

### B. Deployment

1. **Docker Production:** Multi-stage builds, health checks
2. **Database Migration:** Alembic migrations
3. **Monitoring:** Logging, metrics, error tracking
4. **CI/CD:** GitHub Actions for automated deployment

### C. Testing

1. **Backend Tests:** pytest with async support
2. **Mobile Tests:** Flutter integration tests
3. **API Tests:** Postman/Newman collection
4. **Load Tests:** AI service performance

---

# 🎯 Success Criteria

After completing these 3 steps:

✅ **Backend:** Working API with dummy data  
✅ **Mobile:** Login + navigation between screens  
✅ **AI:** Real AI services generating content  
✅ **Integration:** Mobile app using real AI  
✅ **Production Ready:** Deployable with Docker  

**Timeline:** 5-6 weeks total  
**Next Steps:** Web version, advanced features, monetization