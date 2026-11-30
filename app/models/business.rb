class Business < ApplicationRecord
   include PgSearch::Model
  include WebImageAttachments

  pg_search_scope :search, against: [ :business_name, :address ],
    associated_against: {
      rich_text_description: :body
    },
    using: {
      tsearch: { prefix: true }
    }
  belongs_to :user
  has_many :participations, through: :user
  has_many :products, through: :user

  has_one_web_image :main_image, variants: %i[card large]
  has_one_web_image :image_gallery1, variants: %i[card large]
  has_one_web_image :image_gallery2, variants: %i[card large]
  has_one_web_image :image_gallery3, variants: %i[card large]

  has_rich_text :description
  has_rich_text :first_advent_specialities

  validates :business_name, :phone, :address, :billing_address, presence: true

  # Only the domain is stored; "https://" is shown in the form and added for links.
  normalizes :website, with: ->(value) { value.strip.sub(%r{\A(?:https?://)+}i, "") }


  attribute :tags, :json, default: []
  attribute :categories, :json, default: []

  enum :status, [ :pending, :confirmed, :rejected, :deleted ], default: :pending, validate: true

  # Use this scope for every public listing, search, detail page, and map/export.
  # Admin approval decides visibility; only an explicit «Kein Eintrag» membership opts out.
  scope :publicly_visible, -> {
    confirmed.joins(:user).merge(User.active)
      .where.not(user_id: Participation.listing_opted_out.select(:user_id))
  }

  # Deterministic per seed so "load more" pages neither repeat nor skip stores,
  # while a fresh seed on every page load gives each business a fair position.
  scope :shuffled, ->(seed) {
    order(Arel.sql(sanitize_sql_array([ "md5(businesses.id::text || ?)", seed.to_s ])), :id)
  }

  # Rows saved before the domain-only change may still carry a scheme.
  def website_url
    return if website.blank?

    "https://#{website.sub(%r{\A(?:https?://)+}i, "")}"
  end

  def publicly_visible?
    persisted? && self.class.publicly_visible.exists?(id: id)
  end
end
