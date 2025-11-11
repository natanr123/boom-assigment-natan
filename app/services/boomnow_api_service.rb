class BoomnowApiService
  include HTTParty

  attr_reader :client_id, :client_secret, :base_uri

  def initialize
    @client_id = Rails.configuration.boomnow.client_id
    @client_secret = Rails.configuration.boomnow.client_secret
    @base_uri = Rails.configuration.boomnow.api_base_url
    @access_token = nil
    @token_expires_at = nil
    self.class.base_uri(@base_uri)
    # self.class.debug_output $stdout if Rails.env.development? # Enable debug output
  end

  # Get list of available cities
  def get_cities
    ensure_authenticated!

    response = self.class.get(
      "/open_api/v1/listings/cities",
      headers: auth_headers
    )

    handle_response(response)
  rescue StandardError => e
    Rails.logger.error("BoomNow API Error: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
    { error: e.message, status: :service_unavailable }
  end

  # Search for hotels based on city/location and number of adults
  def search_hotels(location:, adults: 2, check_in: nil, check_out: nil)
    ensure_authenticated!

    params = build_search_params(location, adults, check_in, check_out)

    response = self.class.get(
      "/open_api/v1/listings",
      query: params,
      headers: auth_headers
    )

    handle_response(response)
  rescue StandardError => e
    Rails.logger.error("BoomNow API Error: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
    { error: e.message, status: :service_unavailable }
  end

  private

  # Authenticate with BoomNow API according to documentation
  def authenticate
    auth_path = "/open_api/v1/auth/token"

    Rails.logger.info("Attempting authentication to: #{@base_uri}#{auth_path}")

    response = self.class.post(
      auth_path,
      body: {
        client_id: @client_id,
        client_secret: @client_secret
      }.to_json,
      headers: {
        "Content-Type" => "application/json",
        "Accept" => "application/json"
      }
    )

    Rails.logger.info("Auth response code: #{response.code}")

    if response.success?
      @access_token = response.parsed_response["access_token"]
      expires_in = response.parsed_response["expires_in"]
      @token_expires_at = Time.now + expires_in if expires_in
      Rails.logger.info("BoomNow API authentication successful")
    else
      error_details = response.parsed_response rescue response.body
      Rails.logger.error("Authentication failed: #{response.code} - #{response.message}")
      Rails.logger.error("Full URL: #{@base_uri}#{auth_path}")
      Rails.logger.error("Response body: #{error_details}")
      raise "Authentication failed: #{response.code} - #{response.message}"
    end
  end

  # Check if we have a valid access token
  def ensure_authenticated!
    if @access_token.nil? || (@token_expires_at && Time.now >= @token_expires_at)
      authenticate
    end
  end

  # Build authorization headers with Bearer token
  def auth_headers
    {
      "Authorization" => "Bearer #{@access_token}",
      "Content-Type" => "application/json",
      "Accept" => "application/json"
    }
  end

  # Build search parameters according to BoomNow API documentation
  def build_search_params(location, adults, check_in, check_out)
    params = {}

    # Map location to city parameter as per API docs
    params[:city] = location if location.present?
    params[:adults] = adults if adults.present?
    params[:check_in] = check_in if check_in.present?
    params[:check_out] = check_out if check_out.present?

    params.compact
  end

  # Handle API response
  def handle_response(response)
    case response.code
    when 200..299
      {
        data: response.parsed_response,
        status: :ok
      }
    when 401
      {
        error: "Unauthorized - Invalid credentials",
        status: :unauthorized
      }
    when 404
      {
        error: "Resource not found",
        status: :not_found
      }
    when 422
      {
        error: response.parsed_response["errors"] || "Invalid parameters",
        status: :unprocessable_entity
      }
    when 500..599
      {
        error: "BoomNow API server error",
        status: :service_unavailable
      }
    else
      {
        error: "Unexpected response: #{response.code}",
        status: :bad_request
      }
    end
  end
end
