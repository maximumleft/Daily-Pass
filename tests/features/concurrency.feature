Feature: Concurrent billing, cancellation and restart

  Scenario: STOP completes after selection and before the worker reaches the second subscriber
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:310"}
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
      {"subscriberId":"tel:311"}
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
      {"subscriberId":"tel:310","hold":true}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/overlap" using HTTP "POST"
    Then the response code is "202"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:310&waitForDebit=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:311","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:311"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "/jobs/overlap-second" using HTTP "POST"
    Then the response code is "202"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:310","hold":false}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/overlap?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/jobs/overlap-second?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:311"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0,"requestCount":0,"smsCount":2}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:310"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":1,"requestCount":1,"smsCount":2}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:310","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  @before-restart
  Scenario: Operator commits a debit while a job is still waiting for the reply
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:402"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/day-one" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/day-one?wait=1"
    Then the response body contains JSON:
      """
      {"state":"DONE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:401"}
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
      {"subscriberId":"tel:401","hold":true}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/in-flight" using HTTP "POST"
    Then the response code is "202"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:401&waitForDebit=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
    When I request "/audit?subscriberId=tel:401"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"PENDING"}]}
      """

  @after-restart
  Scenario: The interrupted payment remains auditable after both containers restart
    When I request "/jobs/in-flight"
    Then the response body contains JSON:
      """
      {"state":"INTERRUPTED"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:401","hold":false}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/after-restart" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/after-restart?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/status?subscriberId=tel:401"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    When I request "/audit?subscriberId=tel:401"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"UNKNOWN","sequence":1,"referenceId":null}]}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:401"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
