# language: ru
Функциональность: Отписка и границы расчётного дня по UTC

  Сценарий: STOP приходит после списания, пока оператор задерживает ответ
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:601"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:601","hold":true}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/accepted-before-stop" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:601&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":1,"smsCount":1}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:601","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/jobs/accepted-before-stop?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:601"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/after-accepted-stop" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/after-accepted-stop?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:601"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":1,"requestCount":1,"smsCount":3}
      """
    И тело ответа соответствует регулярному выражению:
      """
      ~"sms":\["Welcome to Daily Pass","Daily Pass: 5\.00 XTS\. Reference [a-f0-9]+","Goodbye from Daily Pass"\]~
      """

  Сценарий: STOP во время ожидания отменяет следующую попытку списания
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:602"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:602","codes":["E1326","S1000"]}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/during-grace" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:602&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"chargeCount":0}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:602","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/jobs/during-grace?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:602"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"sequence":1,"status":"E1326"}]}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:602"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"chargeCount":0,"smsCount":2}
      """

  @next-day
  Сценарий: В новом расчётном дне по UTC допускается ровно одно новое списание
    Когда клиент отправляет запрос на "/jobs/next-day" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/next-day?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент отправляет запрос на "/jobs/next-day-repeat" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/next-day-repeat?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:402"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":2,"requestCount":2,"requestKeys":2,"smsCount":3}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:402"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"sequence":1,"status":"S1000","receipt":"SENT"},{"sequence":1,"status":"S1000","receipt":"SENT"}]}
      """
    И тело ответа соответствует регулярному выражению:
      """
      ~"day":"([0-9-]+)".*"day":"(?!\1")[0-9-]+"~
      """
