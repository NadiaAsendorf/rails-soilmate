class GuideStep < ApplicationRecord
  belongs_to :task

  enum :callout_kind, { tip: "tip", warning: "warning", boost: "boost" },
       validate: { allow_nil: true }

  validates :title, :body, presence: true
  validates :position, numericality: { only_integer: true, greater_than: 0 }
end
