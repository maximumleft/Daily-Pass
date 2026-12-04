Feature: Subscriptions and operator callbacks

  Scenario: Repeated opt-in, job submission and daily runs produce one debit and one receipt
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:101"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:101"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    When I request "/jobs/success" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/success?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/success" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/success?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/same-day" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/same-day?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:101"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"subscription":"REGISTERED","requestCount":1,"chargeCount":1,"smsCount":2,"sms":["Welcome to Daily Pass"]}
      """
    And the response body matches:
      """
      ~"referenceId":"([a-f0-9]{32})".*"Daily Pass: 5\.00 XTS\. Reference \1"~
      """
    When I request "/audit?subscriberId=tel:101"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"S1000","sequence":1,"receipt":"SENT"}]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:101","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:101","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:101"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "/jobs/post-stop" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/post-stop?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:101"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"subscription":"UNREGISTERED","chargeCount":1,"requestCount":1,"smsCount":3,"sms":["Goodbye from Daily Pass"]}
      """

  Scenario: Replayed and out-of-order notifications for an opaque alias
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:masked-A","status":"REGISTERED","timeStamp":"2020-01-01T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:masked-A","status":"REGISTERED","timeStamp":"2020-01-01T12:00:00+02:00"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:masked-A"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    When I request "/jobs/alias" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/alias?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:masked-A","status":"UNREGISTERED","timeStamp":"2020-01-02T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:masked-A","status":"REGISTERED","timeStamp":"2020-01-02T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:masked-A","status":"REGISTERED","timeStamp":"2020-01-01T11:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:masked-A","status":"UNREGISTERED","timeStamp":"2020-01-02T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:masked-A"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "/jobs/alias-inactive" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/alias-inactive?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:masked-A"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
