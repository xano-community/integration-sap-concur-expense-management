function "concur_list_report_entries" {
  description = "List expense entries (line items) from SAP Concur, optionally scoped to one report"
  input {
    text report_id? { description = "Report ID to return entries for" }
    int limit? { description = "Maximum number of entries to return" }
  }
  stack {
    var $url { value = $env.CONCUR_BASE_URL ~ "/api/v3.0/expense/entries" }
    var $sep { value = "?" }

    conditional {
      if (($input.report_id != null) && ($input.report_id != "")) {
        var.update $url { value = $url ~ $sep ~ "reportID=" ~ ($input.report_id|url_encode) }
        var.update $sep { value = "&" }
      }
    }
    conditional {
      if (($input.limit != null) && ($input.limit > 0)) {
        var.update $url { value = $url ~ $sep ~ "limit=" ~ ($input.limit|to_text) }
        var.update $sep { value = "&" }
      }
    }

    api.request {
      url = $url
      method = "GET"
      headers = ["Authorization: Bearer " ~ $env.CONCUR_ACCESS_TOKEN, "Accept: application/json"]
      mock = {
        "lists entries": { response: { status: 200, result: { Items: [ { ID: "ENT001", ReportID: "ABC123", ExpenseTypeName: "Airfare", TransactionAmount: 412.30, TransactionCurrencyCode: "USD", TransactionDate: "2026-06-08", VendorDescription: "United Airlines" } ], NextPage: null } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "SAP Concur API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "lists entries" {
    input = { report_id: "ABC123" }
    expect.to_not_be_null ($response.Items)
  }
}
