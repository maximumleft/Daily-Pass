# language: ru
@redelivery
Функциональность: Повторная доставка после недоступности сервиса

  @redelivery-setup
  Сценарий: Абонент получил подтверждение STOP
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8844"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8844","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:8844"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """

  @redelivery-offline
  Сценарий: Оператор принял событие до нового подключения и не смог доставить его сервису
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8844","status":"UNREGISTERED","timeStamp":"2030-01-03T00:00:01Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "502"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8844"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"subscription":"UNREGISTERED","chargeCount":0}
      """

  @redelivery-online
  Сценарий: Повтор старой доставки после нового явного подключения
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8844"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:8844"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8844","status":"UNREGISTERED","timeStamp":"2030-01-03T00:00:01Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8844"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"subscription":"REGISTERED"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:8844"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Дано клиент использует тело запроса из файла "/fixtures/old-unregistration.json"
    И в заголовке запроса "Content-Type" указано значение "application/json"
    Когда клиент отправляет запрос на "/callbacks/subscription" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент отправляет запрос на "/jobs/after-redelivery" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/after-redelivery?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8844"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"subscription":"REGISTERED","chargeCount":1,"requestCount":1}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8844","status":"UNREGISTERED","timeStamp":"2030-01-03T00:00:01.500000Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:8844"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8844"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"subscription":"UNREGISTERED","chargeCount":1}
      """
