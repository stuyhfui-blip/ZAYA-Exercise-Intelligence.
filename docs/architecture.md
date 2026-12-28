# Architecture
Feature-first: `lib/core` (shared), `lib/features/<name>`.
UI depends on repository interfaces; dependencies are passed through constructors.
SQLite (sqflite) with versioned migrations: works offline and suits relational
muscle/exercise data. Exercise IDs are permanent and language-independent.

## Initial contract
Exercise: id, nameEn, nameAr?, status. Muscle: id, nameEn, nameAr?, parent.
