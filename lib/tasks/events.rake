namespace :events do
  desc "Generate missing hero image variants (run after changing Event::HERO_* settings)"
  task hero_variants: :environment do
    Event.with_attached_hero_image.find_each do |event|
      next unless event.hero_image.attached?

      event.process_hero_variants
      puts "Processed #{event.title}"
    end
  end
end
