Feature: API boundaries

  Scenario: Refuse malformed telephone numbers at opt-in
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"masked-C"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "400"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:123a"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "400"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":3}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "400"

  Scenario: Unknown subscriber, job and endpoint
    When I request "/status?subscriberId=tel:999"
    Then the response code is "404"
    When I request "/jobs/not-found?wait=1"
    Then the response code is "404"
    When I request "/unknown"
    Then the response code is "404"
    When I request "http://platform-mock:8080/unknown"
    Then the response code is "404"
    When I request "/health"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"ready":true}
      """

  Scenario: Reject unauthenticated callbacks and carrier requests
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {}
      """
    When I request "/callbacks/subscription" using HTTP "POST"
    Then the response code is "403"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {}
      """
    When I request "/callbacks/sms" using HTTP "POST"
    Then the response code is "403"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {}
      """
    When I request "http://platform-mock:8080/caas/direct/debit" using HTTP "POST"
    Then the response code is "403"

  Scenario: Invalid demo settings do not reach the debit system
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:999","codes":["OTHER"]}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "400"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:999","hold":"true"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "400"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:999","message":"START"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "502"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:999","status":"REGISTERED","timeStamp":"yesterday"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "502"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:999","status":"REGISTERED","timeStamp":"2022-10-10"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "502"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:999","status":"PENDING"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "502"

  Scenario: Reject malformed JSON, non-object JSON and unsupported media types
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "400"
    Given the request body is:
      """
      []
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "400"
    Given the "Content-Type" request header is "text/plain"
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "415"

  Scenario: Invalid recipient rejects the whole SMS batch
    Given the request body contains "/fixtures/recipients.json"
    And the "Content-Type" request header is "application/json"
    When I request "http://platform-mock:8080/sms/send" using HTTP "POST"
    Then the response code is "400"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:707"
    Then the response body contains JSON:
      """
      {"smsCount":0}
      """
