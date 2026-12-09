/// Versioned schema migrations. Never edit a shipped migration; append a new
/// one and bump [schemaVersion]. Tables prefixed `content_` hold published
/// educational content (replaceable); tables prefixed `user_` hold personal
/// data (never deleted by content updates or download removal).
const schemaVersion = 8;

const Map<int, List<String>> migrations = {
  1: [
    '''
    CREATE TABLE app_meta (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE content_package (
      id TEXT PRIMARY KEY,
      version INTEGER NOT NULL,
      channel TEXT NOT NULL,
      installed_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE content_item (
      id TEXT NOT NULL,
      locale TEXT NOT NULL,
      type TEXT NOT NULL,
      version INTEGER NOT NULL,
      review_status TEXT NOT NULL,
      package_id TEXT NOT NULL,
      payload TEXT NOT NULL,
      PRIMARY KEY (id, locale)
    )
    ''',
    'CREATE INDEX idx_content_item_type ON content_item(type)',
    '''
    CREATE TABLE user_profile (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      interface_locale TEXT NOT NULL,
      region TEXT NOT NULL,
      profession TEXT NOT NULL,
      learner_status TEXT NOT NULL,
      objectives TEXT NOT NULL,
      exam_date TEXT,
      daily_goal_minutes INTEGER NOT NULL,
      research_interests TEXT NOT NULL,
      notify_daily_case INTEGER NOT NULL,
      notify_daily_evidence INTEGER NOT NULL,
      notify_time TEXT NOT NULL,
      theme_mode TEXT NOT NULL,
      onboarding_completed_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
    ''',
    '''
    CREATE TABLE user_entitlement (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      trial_started_at TEXT,
      lifetime_purchased_at TEXT,
      purchase_source TEXT,
      verified_at TEXT
    )
    ''',
    '''
    CREATE TABLE user_lesson_progress (
      lesson_id TEXT PRIMARY KEY,
      next_exercise_index INTEGER NOT NULL,
      exercise_count INTEGER NOT NULL,
      correct_count INTEGER NOT NULL,
      started_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      completed_at TEXT
    )
    ''',
    '''
    CREATE TABLE user_exercise_attempt (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      exercise_id TEXT NOT NULL,
      lesson_id TEXT NOT NULL,
      objective_ids TEXT NOT NULL,
      correct INTEGER NOT NULL,
      answer TEXT NOT NULL,
      answered_at TEXT NOT NULL
    )
    ''',
    'CREATE INDEX idx_attempt_exercise ON user_exercise_attempt(exercise_id)',
  ],
  // Partial credit for recall answers (0–1); null for all-or-nothing items.
  2: ['ALTER TABLE user_exercise_attempt ADD COLUMN score REAL'],
  3: [
    'ALTER TABLE user_profile ADD COLUMN speech_notice_accepted_at TEXT',
    'ALTER TABLE user_exercise_attempt ADD COLUMN input_mode TEXT',
  ],
  4: [
    '''
    CREATE TABLE user_review_item (
      exercise_id TEXT PRIMARY KEY,
      lesson_id TEXT NOT NULL,
      objective_ids TEXT NOT NULL,
      streak INTEGER NOT NULL,
      interval_days INTEGER NOT NULL,
      ease REAL NOT NULL,
      lapses INTEGER NOT NULL,
      due_on TEXT NOT NULL,
      last_reviewed_on TEXT NOT NULL,
      recent_scores TEXT NOT NULL
    )
    ''',
    'CREATE INDEX idx_review_due ON user_review_item (due_on)',
  ],
  5: [
    '''
    CREATE TABLE user_achievement (
      id TEXT PRIMARY KEY,
      unlocked_at TEXT NOT NULL
    )
    ''',
  ],
  6: [
    '''
    CREATE TABLE user_case_session (
      id TEXT PRIMARY KEY,
      case_id TEXT NOT NULL,
      case_version INTEGER NOT NULL,
      started_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      completed_at TEXT,
      state TEXT NOT NULL,
      score REAL,
      safety_flagged INTEGER
    )
    ''',
    'CREATE INDEX idx_case_session_case ON user_case_session (case_id)',
  ],
  7: [
    '''
    CREATE TABLE user_exam_session (
      id TEXT PRIMARY KEY,
      blueprint_id TEXT NOT NULL,
      kind TEXT NOT NULL,
      mode TEXT NOT NULL,
      started_at TEXT NOT NULL,
      updated_at TEXT NOT NULL,
      submitted_at TEXT,
      state TEXT NOT NULL,
      correct INTEGER,
      total INTEGER
    )
    ''',
    'CREATE INDEX idx_exam_session_blueprint ON user_exam_session (blueprint_id)',
  ],
  8: [
    'ALTER TABLE user_profile ADD COLUMN content_locale TEXT',
    'ALTER TABLE user_profile ADD COLUMN speech_locale TEXT',
    'ALTER TABLE user_profile ADD COLUMN text_scale REAL',
    'ALTER TABLE user_profile ADD COLUMN reduce_motion INTEGER NOT NULL DEFAULT 0',
  ],
};
