function "concur_list_users" {
  description = "List users from SAP Concur, with optional email filter"
  input {
    text primary_email? { description = "Filter by primary email address" }
    int limit? { description = "Maximum number of users to return" }
  }
  stack {
    var $url { value = $env.CONCUR_BASE_URL ~ "/api/v3.0/common/users" }
    var $sep { value = "?" }

    conditional {
      if (($input.primary_email != null) && ($input.primary_email != "")) {
        var.update $url { value = $url ~ $sep ~ "primaryEmail=" ~ ($input.primary_email|url_encode) }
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
        "lists users": { response: { status: 200, result: { Items: [ { ID: "U-001", LoginID: "ada@example.com", EmailAddress: "ada@example.com", FirstName: "Ada", LastName: "Lovelace", Active: true } ], NextPage: null } } }
      }
    } as $api_result

    precondition (($api_result.response.status >= 200) && ($api_result.response.status < 300)) {
      error_type = "standard"
      error = "SAP Concur API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "lists users" {
    input = { limit: 25 }
    expect.to_not_be_null ($response.Items)
  }
}
