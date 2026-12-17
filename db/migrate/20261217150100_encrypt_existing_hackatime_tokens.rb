class EncryptExistingHackatimeTokens < ActiveRecord::Migration[8.1]
  def up
    previous = ActiveRecord::Encryption.config.support_unencrypted_data
    ActiveRecord::Encryption.config.support_unencrypted_data = true
    User.reset_column_information

    connection.select_rows(
      "SELECT id, hackatime_token FROM users WHERE hackatime_token IS NOT NULL AND hackatime_token <> ''"
    ).each do |id, token|
      next if ActiveRecord::Encryption.encryptor.encrypted?(token)

      User.find(id).update_columns(hackatime_token: token)
    end
  ensure
    ActiveRecord::Encryption.config.support_unencrypted_data = previous
    User.reset_column_information
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
