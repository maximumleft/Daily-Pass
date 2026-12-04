Feature: Registration recovery and event ordering

  Scenario: Confirmed welcome rejection retries the SMS only and billing waits for delivery
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:911","fault":"rejectSms"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:911"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "502"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:911"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"subscription":"REGISTERED","smsCount":0}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:911","status":"REGISTERED","timeStamp":"2020-06-01T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:911"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVATING"}
      """
    When I request "/jobs/incomplete-welcome" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/incomplete-welcome?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:911"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":0,"chargeCount":0,"smsCount":0}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:911","fault":"rejectSubscription"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:911"}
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
      {"subscriberId":"tel:911"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:911"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"smsCount":1,"sms":["Welcome to Daily Pass"]}
      """
    When I request "/jobs/completed-welcome" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/completed-welcome?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:911"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":2}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:911","fault":"none"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:911","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  Scenario: A historic unsubscribe cannot cancel an explicit re-registration; a newer unsubscribe can
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:912","status":"REGISTERED","timeStamp":"2020-06-03T10:00:00Z"}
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
      {"subscriberId":"tel:912","status":"UNREGISTERED","timeStamp":"2020-06-04T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:912"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:912"}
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
      {"subscriberId":"tel:912","status":"UNREGISTERED","timeStamp":"2020-06-02T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:912"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    When I request "/jobs/after-re-registration" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/after-re-registration?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:912"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"subscription":"REGISTERED","chargeCount":1,"requestCount":1}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:912","status":"UNREGISTERED","timeStamp":"2020-06-05T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:912"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """

  Scenario: A lost welcome acknowledgement cannot produce a duplicate SMS or a charge
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:913","fault":"loseSmsReply"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:913"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "502"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:913","fault":"none"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:913","status":"REGISTERED","timeStamp":"2020-06-01T10:00:00Z"}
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
      {"subscriberId":"tel:913"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "503"
    When I request "/jobs/uncertain-welcome" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/uncertain-welcome?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:913"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":0,"chargeCount":0,"smsCount":1,"sms":["Welcome to Daily Pass"]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:913","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:913"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
