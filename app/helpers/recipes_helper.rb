module RecipesHelper
  # Volume of an ingredient in ml for batching into a real container, or nil when it can't be measured.
  # Measured's :oz is the imperial ounce (28.4 ml), but recipes and jiggers use US ounces (29.6 ml).
  # Using imperial here would overfill the container by about 4%.
  def batch_volume_ml(reagent_amount)
    return if reagent_amount.unitless?

    unit = reagent_amount.unit == 'oz' ? 'us_oz' : reagent_amount.unit
    Measured::Volume.new(reagent_amount.amount, unit).convert_to('ml').value.to_f.round(4)
  end
end
