Feature: Cancellation boundaries and UTC billing days

  Scenario: STOP arrives while the operator holds a committed debit reply
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:601"}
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
      {"subscriberId":"tel:601","hold":true}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/accepted-before-stop" using HTTP "POST"
    Then the response code is "202"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:601&waitForDebit=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":1,"smsCount":1}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:601","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/jobs/accepted-before-stop?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/status?subscriberId=tel:601"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "/jobs/after-accepted-stop" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/after-accepted-stop?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:601"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":1,"requestCount":1,"smsCount":3}
      """
    And the response body matches:
      """
      ~"sms":\["Welcome to Daily Pass","Daily Pass: 5\.00 XTS\. Reference [a-f0-9]+","Goodbye from Daily Pass"\]~
      """

  Scenario: STOP during the grace period cancels the pending retry
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:602"}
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
      {"subscriberId":"tel:602","codes":["E1326","S1000"]}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/during-grace" using HTTP "POST"
    Then the response code is "202"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:602&waitForDebit=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":0}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:602","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/jobs/during-grace?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/audit?subscriberId=tel:602"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"sequence":1,"status":"E1326"}]}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:602"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":0,"smsCount":2}
      """

  @next-day
  Scenario: A new UTC day permits exactly one additional debit
    When I request "/jobs/next-day" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/next-day?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/next-day-repeat" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/next-day-repeat?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:402"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":2,"requestCount":2,"requestKeys":2,"smsCount":3}
      """
    When I request "/audit?subscriberId=tel:402"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"sequence":1,"status":"S1000","receipt":"SENT"},{"sequence":1,"status":"S1000","receipt":"SENT"}]}
      """
    And the response body matches:
      """
      ~"day":"([0-9-]+)".*"day":"(?!\1")[0-9-]+"~
      """
