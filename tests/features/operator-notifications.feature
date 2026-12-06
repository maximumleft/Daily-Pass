# language: ru
Функциональность: Границы отписки и порядка событий

  Сценарий: Оператор уже принял запрос, затем прислал UNREGISTERED до проведения списания
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8811"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8811","fault":"holdBeforeDebit"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/review-queued" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/review-queued?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8811"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"codes":["RECEIVED"],"chargeCount":0}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8811","status":"UNREGISTERED","timeStamp":"2026-02-01T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:8811"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8811"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"codes":["REVOKED"],"chargeCount":0,"subscription":"UNREGISTERED"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8811","fault":"none"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8811&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"codes":["E1308"],"requestCount":1,"chargeCount":0,"subscription":"UNREGISTERED"}
      """

  Сценарий: Точное событие регистрации позже точного события отписки в той же секунде
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8812","status":"UNREGISTERED","timeStamp":"2026-02-01T10:00:00.000000Z"}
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
      {"subscriberId":"tel:8812","status":"REGISTERED","timeStamp":"2026-02-01T10:00:00.500000Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:8812"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8812"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"subscription":"REGISTERED"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8812","status":"UNREGISTERED","timeStamp":"2026-03-01T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """

  Сценарий: Абонент повторно подключился после STOP и уже принятого события оператора
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8813","status":"REGISTERED","timeStamp":"2026-02-01T10:00:00Z"}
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
      {"subscriberId":"tel:8813","message":"STOP"}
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
      {"subscriberId":"tel:8813","status":"UNREGISTERED","timeStamp":"2026-02-03T10:00:00Z"}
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
      {"subscriberId":"tel:8813"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:8813"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8813","status":"UNREGISTERED","timeStamp":"2026-02-02T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:8813"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8813","status":"UNREGISTERED","timeStamp":"2026-02-03T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:8813"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8813"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"subscription":"REGISTERED"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8813","status":"UNREGISTERED","timeStamp":"2026-03-01T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
