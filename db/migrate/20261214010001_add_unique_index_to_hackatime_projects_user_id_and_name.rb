class AddUniqueIndexToHackatimeProjectsUserIdAndName < ActiveRecord::Migration[8.1]
  def up
    say_with_time "Deduplicating hackatime_projects by (user_id, name)" do
      conflicting = select_value(<<~SQL).to_i
        WITH linked AS (
          SELECT
            hp.user_id,
            hp.name,
            COUNT(*) AS linked_count
          FROM hackatime_projects hp
          JOIN project_hackatime_projects php ON php.hackatime_project_id = hp.id
          WHERE hp.name IS NOT NULL
          GROUP BY hp.user_id, hp.name
          HAVING COUNT(*) > 1
        )
        SELECT COUNT(*) FROM linked;
      SQL

      if conflicting.positive?
        raise ActiveRecord::IrreversibleMigration,
              "Cannot deduplicate hackatime_projects automatically: \#{conflicting} (user_id, name) group(s) have multiple rows linked to projects. "           "Resolve these links manually so at most one row per (user_id, name) is linked, then rerun the migration."
      end

      # Repoint a duplicate's project link to the keeper when the keeper has no link.
      execute <<~SQL
        WITH ranked AS (
          SELECT
            id,
            user_id,
            name,
            ROW_NUMBER() OVER (
              PARTITION BY user_id, name
              ORDER BY
                (EXISTS (
                  SELECT 1
                  FROM project_hackatime_projects php
                  WHERE php.hackatime_project_id = hackatime_projects.id
                )) DESC,
                id ASC
            ) AS rn
          FROM hackatime_projects
          WHERE name IS NOT NULL
        ),
        keepers AS (
          SELECT id, user_id, name
          FROM ranked
          WHERE rn = 1
        )
        UPDATE project_hackatime_projects php
        SET hackatime_project_id = keepers.id
        FROM hackatime_projects dup
        JOIN keepers ON keepers.user_id = dup.user_id AND keepers.name = dup.name
        WHERE php.hackatime_project_id = dup.id
          AND dup.id <> keepers.id
          AND NOT EXISTS (
            SELECT 1
            FROM project_hackatime_projects existing
            WHERE existing.hackatime_project_id = keepers.id
          );
      SQL

      # If both duplicate and keeper are linked, drop the duplicate link so the duplicate row can be removed.
      execute <<~SQL
        WITH ranked AS (
          SELECT
            id,
            ROW_NUMBER() OVER (
              PARTITION BY user_id, name
              ORDER BY
                (EXISTS (
                  SELECT 1
                  FROM project_hackatime_projects php
                  WHERE php.hackatime_project_id = hackatime_projects.id
                )) DESC,
                id ASC
            ) AS rn
          FROM hackatime_projects
          WHERE name IS NOT NULL
        )
        DELETE FROM project_hackatime_projects php
        USING ranked
        WHERE php.hackatime_project_id = ranked.id
          AND ranked.rn > 1;
      SQL

      # Remove duplicate hackatime_project rows.
      execute <<~SQL
        WITH ranked AS (
          SELECT
            id,
            ROW_NUMBER() OVER (
              PARTITION BY user_id, name
              ORDER BY
                (EXISTS (
                  SELECT 1
                  FROM project_hackatime_projects php
                  WHERE php.hackatime_project_id = hackatime_projects.id
                )) DESC,
                id ASC
            ) AS rn
          FROM hackatime_projects
          WHERE name IS NOT NULL
        )
        DELETE FROM hackatime_projects hp
        USING ranked
        WHERE hp.id = ranked.id
          AND ranked.rn > 1;
      SQL
    end

    add_index :hackatime_projects, %i[user_id name], unique: true
  end

  def down
    remove_index :hackatime_projects, column: %i[user_id name]
  end
end
