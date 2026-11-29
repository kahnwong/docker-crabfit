FROM rust:1.79.0-bookworm AS builder
WORKDIR /build

# hadolint ignore=DL3022
COPY --from=upstream / .

# SQLite cannot ALTER TABLE ADD FOREIGN KEY. Rebuild transactionally,
# preserving rows from any previous, partially completed migration.
# hadolint ignore=DL3059
RUN <<'SH'
perl -0777 -i -pe '
  s/use sea_orm_migration::prelude::\*;/use sea_orm_migration::prelude::*;\nuse sea_orm_migration::sea_orm::{ConnectionTrait, DbBackend};/ == 1 or die "Migration imports changed";
  s~        // Relation\n~        // Relation\n        if manager.get_database_backend() == DbBackend::Sqlite {\n            manager.get_connection().execute_unprepared(r#"\n                BEGIN;\n                CREATE TABLE person_with_fk (\n                    name TEXT NOT NULL,\n                    password_hash TEXT,\n                    created_at TEXT NOT NULL,\n                    availability TEXT NOT NULL,\n                    event_id TEXT NOT NULL,\n                    PRIMARY KEY (event_id, name),\n                    FOREIGN KEY (event_id) REFERENCES event(id)\n                        ON DELETE CASCADE ON UPDATE CASCADE\n                );\n                INSERT INTO person_with_fk (name, password_hash, created_at, availability, event_id)\n                    SELECT name, password_hash, created_at, availability, event_id FROM person;\n                DROP TABLE person;\n                ALTER TABLE person_with_fk RENAME TO person;\n                COMMIT;\n            "#).await?;\n        } else {\n~ == 1 or die "Migration relation changed";
  s~        println!\(" done"\);~        }\n\n        println!(" done");~ == 1 or die "Migration end changed";
' adaptors/sql/src/migration/m01_setup_tables.rs
SH

# hadolint ignore=DL3059
RUN cargo build --locked --release --features sql-adaptor

FROM debian:bookworm-slim

# hadolint ignore=DL3008
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates libssl3 curl \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --uid 10001 --create-home app \
    && mkdir /data && chown app:app /data
COPY --from=builder /build/target/release/crabfit-api /usr/local/bin/crabfit-api

USER app
EXPOSE 3000
CMD ["crabfit-api"]
