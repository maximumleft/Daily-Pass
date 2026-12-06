# language: ru
Функциональность: Подключение подписки и уведомления оператора

  Сценарий: Повторное подключение и повторные запуски биллинга за день дают одно списание и одну квитанцию
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:101"}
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
      {"subscriberId":"tel:101"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/success" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/success?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент отправляет запрос на "/jobs/success" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/success?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент отправляет запрос на "/jobs/same-day" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/same-day?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:101"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"subscription":"REGISTERED","requestCount":1,"chargeCount":1,"smsCount":2,"sms":["Welcome to Daily Pass"]}
      """
    И тело ответа соответствует регулярному выражению:
      """
      ~"referenceId":"([a-f0-9]{32})".*"Daily Pass: 5\.00 XTS\. Reference \1"~
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:101"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"status":"S1000","sequence":1,"receipt":"SENT"}]}
      """
    И тело ответа соответствует регулярному выражению:
      """
      ~"referenceId":"[a-f0-9]{32}"~
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:101","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:101","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:101"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/post-stop" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/post-stop?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:101"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"subscription":"UNREGISTERED","chargeCount":1,"requestCount":1,"smsCount":3,"sms":["Goodbye from Daily Pass"]}
      """

  Сценарий: Сервис обрабатывает дубликаты и запоздавшие уведомления для абонента с маскированным идентификатором
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:masked-A","status":"REGISTERED","timeStamp":"2020-01-01T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:masked-A","status":"REGISTERED","timeStamp":"2020-01-01T12:00:00+02:00"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:masked-A"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/alias" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/alias?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:masked-A","status":"UNREGISTERED","timeStamp":"2020-01-02T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:masked-A","status":"REGISTERED","timeStamp":"2020-01-02T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:masked-A","status":"REGISTERED","timeStamp":"2020-01-01T11:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:masked-A","status":"UNREGISTERED","timeStamp":"2020-01-02T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:masked-A"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/alias-inactive" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/alias-inactive?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:masked-A"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
