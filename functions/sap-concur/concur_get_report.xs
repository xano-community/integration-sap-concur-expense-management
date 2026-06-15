function "concur_get_report" {
  description = "Retrieve a single SAP Concur expense report by ID"
  input {
    text report_id { description = "The expense report ID" }
  }
  stack {
    api.request {
      url = $env.CONCUR_BASE_URL ~ "/api/v3.0/expense/reports/" ~ ($input.report_id|url_encode)
      method = "GET"
      headers = ["Authorization: Bearer " ~ $env.CONCUR_ACCESS_TOKEN, "Accept: application/json"]
      mock = {
        "gets report": { response: { status: 200, result: { ID: "ABC123", Name: "June Travel", Total: 845.50, CurrencyCode: "USD", ApprovalStatusName: "Submitted & Pending Approval", OwnerLoginID: "ada@example.com" } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "SAP Concur API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "gets report" {
    input = { report_id: "ABC123" }
    expect.to_not_be_null ($response.ID)
  }
}
