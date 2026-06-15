function "concur_get_user" {
  description = "Retrieve a single SAP Concur user by ID"
  input {
    text user_id { description = "The Concur user ID" }
  }
  stack {
    api.request {
      url = $env.CONCUR_BASE_URL ~ "/api/v3.0/common/users/" ~ ($input.user_id|url_encode)
      method = "GET"
      headers = ["Authorization: Bearer " ~ $env.CONCUR_ACCESS_TOKEN, "Accept: application/json"]
      mock = {
        "gets user": { response: { status: 200, result: { ID: "U-001", LoginID: "ada@example.com", EmailAddress: "ada@example.com", FirstName: "Ada", LastName: "Lovelace", Active: true } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "SAP Concur API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "gets user" {
    input = { user_id: "U-001" }
    expect.to_not_be_null ($response.ID)
  }
}
