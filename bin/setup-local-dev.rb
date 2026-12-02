raise "Local development only" unless Rails.env.development? && ENV["DB_HOST"] == "db"

email = ENV.fetch("DEV_EMAIL")
unless User.find_by_email_with_legacy_fallback(email)
  Family.transaction do
    family = Family.create!(name: "Sviluppo locale", currency: "EUR", country: "IT", locale: "it",
                            timezone: "Europe/Rome", date_format: "%d/%m/%Y")
    user = family.users.create!(email: email, password: ENV.fetch("DEV_PASSWORD"), first_name: "Mattia",
                                role: "super_admin", locale: "it", onboarded_at: Time.current)
    user.update!(ai_enabled: true, show_ai_sidebar: true)
  end
end

user = User.find_by_email_with_legacy_fallback(email)
if user.family.accounts.none?
  Family.transaction do
    family = user.family
    account = family.accounts.create!(name: "Conto corrente (demo)", owner: user,
                                      accountable: Depository.new(subtype: "checking"), currency: "EUR", balance: 3000)
    opening = Account::OpeningBalanceManager.new(account).set_opening_balance(balance: 3000, date: 6.months.ago.to_date)
    raise opening.error.to_s unless opening.success?

    { "Stipendio" => -2200, "Affitto" => 750, "Spesa" => 250, "Trasporti" => 80 }.each do |name, amount|
      category = family.categories.find_or_create_by!(name: name)
      6.times do |index|
        account.entries.create!(name: "#{name} (demo)", amount: amount, currency: "EUR",
                                date: Date.current.beginning_of_month - index.months,
                                entryable: Transaction.new(category: category))
      end
    end
    account.sync_later
  end
end

result = VectorStore::Pgvector.new.search(store_id: "local-development-setup", query: "ping")
raise result.error.to_s unless result.success?
puts "Local development account and vector storage ready."
