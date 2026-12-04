Feature: Recoverable failures and ambiguous operator replies

  Scenario: Missing operator reference leaves the accepted debit unresolved
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:501"}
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
      {"subscriberId":"tel:501","fault":"omitReference"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/no-ref" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/no-ref?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/no-ref-again" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/no-ref-again?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:501"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
    When I request "/audit?subscriberId=tel:501"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"UNKNOWN","referenceId":null}]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:501"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:501","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  Scenario: Receipt delivery failure does not repeat the successful debit
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:502"}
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
      {"subscriberId":"tel:502","fault":"rejectSms"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/receipt-failure" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/receipt-failure?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/receipt-failure-repeat" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/receipt-failure-repeat?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:502"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
    When I request "/audit?subscriberId=tel:502"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"S1000","receipt":"UNCONFIRMED"}]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:502"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:502","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  Scenario: An operator failure during STOP blocks billing until unsubscribe can finish
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:503"}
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
      {"subscriberId":"tel:503","fault":"rejectSubscription"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:503","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "502"
    When I request "/status?subscriberId=tel:503"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"STOPPING"}
      """
    When I request "/jobs/stopping" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/stopping?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:503"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":0,"chargeCount":0}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:503"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:503","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:503"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """

  Scenario: Concurrent job honours the retry time after an insufficient balance
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:504"}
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
      {"subscriberId":"tel:504","codes":["E1326","S1000"]}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/backoff-first" using HTTP "POST"
    Then the response code is "202"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:504&waitForDebit=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1}
      """
    When I request "/jobs/backoff-second" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/backoff-second?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/backoff-first?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/audit?subscriberId=tel:504"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"E1326","sequence":1},{"status":"S1000","sequence":2}]}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:504"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":2,"requestKeys":1,"chargeCount":1}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:504","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  Scenario: The operator itself deduplicates replayed successful debits
    Given the request body contains "/fixtures/debit.json"
    And the "Content-Type" request header is "application/json"
    When I request "http://platform-mock:8080/caas/direct/debit" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000","externalTrxId":"demo-replay"}
      """
    Given the request body contains "/fixtures/debit.json"
    And the "Content-Type" request header is "application/json"
    When I request "http://platform-mock:8080/caas/direct/debit" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"E1337","externalTrxId":"demo-replay"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=alias-replay"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":1,"requestCount":2,"requestKeys":1,"codes":["S1000","E1337"]}
      """

  Scenario: Direct debit rejects fractional precision beyond two decimals
    Given the request body contains "/fixtures/amount.json"
    And the "Content-Type" request header is "application/json"
    When I request "http://platform-mock:8080/caas/direct/debit" using HTTP "POST"
    Then the response code is "400"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=alias-invalid"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":0,"chargeCount":0}
      """

  @storage-outage
  Scenario: An unavailable subscriber database returns an explicit service error
    When I request "/status?subscriberId=tel:401"
    Then the response code is "503"
    And the response body contains JSON:
      """
      {"error":"Storage unavailable"}
      """
