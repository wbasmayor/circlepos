class Api::Challenge < Api::ApplicationController

  # Ideally we write this elsewhere, in a model or some default config, but for demo visibility we are writing it here
  # The contract only allows 24 or 36 (not anything in between), and months is optional: missing means 24
  ALLOWED_MONTHS = [24, 36].freeze
  DEFAULT_MONTH = 24

  def monthly_comparison
    # validate params - store_id, months - minimun 24, max 36
    store  = Store.find_by(id: params[:store_id])
    months = params[:months].present? ? params[:months].to_i : DEFAULT_MONTH # default
    if store.present? and valid_month_range?(months)
      # Code assumption, this will excecute the contract and return the promise in its correct shape as per 
      # https://challenge.circlepos.com/challenge-api
      data = MonthlyComparisonService.new(store.id, months, params[:category_id], params[:channel])
    end

    if data.present?
      render json: data, status: :ok
    else
      render json: { error: "Invalid request: store_id must be an existing store and months must be 24 or 36" },
             status: :unprocessable_entity
    end
  end


  private

    def valid_month_range?(range)
      # params arrive as strings ("24"); Integer(..., exception: false) gives nil for "abc" or "24.5", not 0
      ALLOWED_MONTHS.include?(Integer(range, exception: false))
    end
end
