Feature: Durable debit decisions and retries

  Scenario: E1326 can recover with the original transaction key
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:200"}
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
      {"subscriberId":"tel:200","codes":["E1326","S1000"]}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/retry-E1326" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/retry-E1326?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:200"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":2,"requestKeys":1,"codes":["E1326","S1000"],"chargeCount":1,"smsCount":2}
      """
    When I request "/audit?subscriberId=tel:200"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"E1326","sequence":1},{"status":"S1000","sequence":2}]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:200","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  Scenario: E1318 can recover with the original transaction key
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:201"}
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
      {"subscriberId":"tel:201","codes":["E1318","S1000"]}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/retry-E1318" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/retry-E1318?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:201"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":2,"requestKeys":1,"codes":["E1318","S1000"],"chargeCount":1,"smsCount":2}
      """
    When I request "/audit?subscriberId=tel:201"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"E1318","sequence":1},{"status":"S1000","sequence":2}]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:201","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  Scenario: Three unsuccessful attempts exhaust the daily grace period
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:202"}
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
      {"subscriberId":"tel:202","codes":["E1326"]}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/exhaust" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/exhaust?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/exhaust-repeat" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/exhaust-repeat?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:202"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":3,"chargeCount":0,"requestKeys":1,"smsCount":1}
      """
    When I request "/audit?subscriberId=tel:202"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"sequence":3,"status":"E1326","retryAt":null}]}
      """
    When I request "/status?subscriberId=tel:202"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:202","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  Scenario: A permanent error suspends the subscriber
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:203"}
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
      {"subscriberId":"tel:203","codes":["E1308"]}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/permanent" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/permanent?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/status?subscriberId=tel:203"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"SUSPENDED"}
      """
    When I request "/jobs/suspended" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/suspended?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:203"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":0,"smsCount":1}
      """
    When I request "/audit?subscriberId=tel:203"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"E1308","retryAt":null}]}
      """

  Scenario: Duplicate response is terminal and does not fabricate a receipt
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:204"}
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
      {"subscriberId":"tel:204","codes":["E1337"]}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/duplicate" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/duplicate?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/duplicate-repeat" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/duplicate-repeat?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/audit?subscriberId=tel:204"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"E1337","referenceId":null,"retryAt":null}]}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:204"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":0,"smsCount":1}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:204","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  Scenario: Operator took the money and the acknowledgement was lost
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:205"}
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
      {"subscriberId":"tel:205","fault":"loseReply"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/uncertain" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/uncertain?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/uncertain-repeat" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/uncertain-repeat?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/audit?subscriberId=tel:205"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"UNKNOWN","referenceId":null,"retryAt":null}]}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:205"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:205","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
