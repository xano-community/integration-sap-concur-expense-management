function "concur_list_reports" {
  description = "List expense reports from SAP Concur, with optional user and approval-status filters"
  input {
    text user? { description = "Login ID / email of the report owner to filter by" }
    text approval_status_code? { description = "Approval status code, e.g. A_PEND (pending), A_APPR (approved)" }
    int limit? { description = "Maximum number of reports to return" }
  }
  stack {
    var $url { value = $env.CONCUR_BASE_URL ~ "/api/v3.0/expense/reports" }
    var $sep { value = "?" }

    conditional {
      if (($input.user != null) && ($input.user != "")) {
        var.update $url { value = $url ~ $sep ~ "user=" ~ ($input.user|url_encode) }
        var.update $sep { value = "&" }
      }
    }
    conditional {
      if (($input.approval_status_code != null) && ($input.approval_status_code != "")) {
        var.update $url { value = $url ~ $sep ~ "approvalStatusCode=" ~ ($input.approval_status_code|url_encode) }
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
        "lists reports": { response: { status: 200, result: { Items: [ { ID: "ABC123", Name: "June Travel", Total: 845.50, CurrencyCode: "USD", ApprovalStatusName: "Submitted & Pending Approval", OwnerName: "Ada Lovelace", SubmitDate: "2026-06-10" } ], NextPage: null, TotalCount: 1 } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "SAP Concur API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "lists reports" {
    input = { limit: 25 }
    expect.to_not_be_null ($response.Items)
  }
}
