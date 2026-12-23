import { Controller } from "@hotwired/stimulus"

const ML_PER_UNIT = { ml: 1, l: 1000, oz: 29.5735 }

export default class extends Controller {
  static targets = ["amount", "servings", "mode", "servingsFields", "sizeFields", "size", "sizeUnit", "water", "summary"]

  // Browsers can restore form values on reload, so sync the page with them.
  connect() {
    this.scale()
  }

  scale() {
    const bySize = this.modeTarget.value === "size"
    this.servingsFieldsTarget.hidden = bySize
    this.sizeFieldsTargets.forEach((fields) => { fields.hidden = !bySize })
    this.summaryTarget.hidden = !bySize

    if (bySize) {
      this.scaleToSize()
    } else {
      this.renderAmounts(Number(this.servingsTarget.value))
    }
  }

  scaleToSize() {
    const recipeMl = this.amountTargets.reduce((total, amount) => total + this.baseMl(amount), 0)
    const sizeMl = Number(this.sizeTarget.value) * ML_PER_UNIT[this.sizeUnitTarget.value]

    if (recipeMl <= 0) {
      this.renderAmounts(1)
      this.summaryTarget.textContent = "This recipe has no measured ingredients to scale."
      return
    }

    if (!(sizeMl > 0)) {
      this.renderAmounts(1)
      this.summaryTarget.textContent = "Enter a container size to scale the recipe."
      return
    }

    const waterPercent = Number(this.waterTarget.value)
    if (!(waterPercent >= 0 && waterPercent < 100)) {
      this.renderAmounts(1)
      this.summaryTarget.textContent = "Enter a water percentage from 0 to 99."
      return
    }

    // Water is a share of the full container, so the ingredients fill what's left.
    const waterMl = sizeMl * waterPercent / 100
    const factor = (sizeMl - waterMl) / recipeMl
    this.renderAmounts(factor, { showMl: true })

    const water = waterMl > 0
      ? `Add ${this.formatAmount(waterMl / ML_PER_UNIT.oz, 2)} oz (${this.formatAmount(waterMl, 1)} ml) water to fill the container.`
      : "Fills the container with no added water."
    const summary = [`Makes about ${this.formatAmount(factor, 1)} servings.`, water]
    if (this.amountTargets.some((amount) => !this.isMeasured(amount))) {
      summary.push("Ingredients with an unknown unit are scaled but don't count toward the container size.")
    }
    this.summaryTarget.textContent = summary.join(" ")
  }

  renderAmounts(factor, { showMl = false } = {}) {
    this.amountTargets.forEach((amount) => {
      const { cocktailScaleBaseAmount, cocktailScaleUnit: unit } = amount.dataset
      const scaledAmount = this.formatAmount(Number(cocktailScaleBaseAmount) * factor, showMl ? 2 : 3)
      const ml = showMl && this.isMeasured(amount) && unit !== "ml"
        ? ` (${this.formatAmount(this.baseMl(amount) * factor, 1)} ml)`
        : ""
      amount.textContent = `${scaledAmount} ${unit}${ml}`
    })
  }

  isMeasured(amount) {
    return amount.dataset.cocktailScaleBaseMl !== undefined
  }

  baseMl(amount) {
    return Number(amount.dataset.cocktailScaleBaseMl || 0)
  }

  formatAmount(amount, decimals) {
    return Number(amount.toFixed(decimals)).toString()
  }
}
