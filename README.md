# ფოლადის დუელი

ტანკების თამაში ბრაუზერში 2-4 მოთამაშისთვის. მასპინძელი ქმნის ოთახს, დანარჩენები კოდით შედიან. ბოლო გადარჩენილი იგებს.

თამაში: https://zviadchanturia.github.io/tanks/

კავშირი: საჯარო MQTT სერვერები (Eclipse, shiftr.io, EMQX, HiveMQ, Mosquitto) და [MQTT.js](https://github.com/mqttjs/MQTT.js) (MIT).

## საკუთარი სერვერი (Cloudflare)

`server/` საქაღალდეში არის პატარა სერვერი (Cloudflare Worker + Durable Object), რომელიც თითო ოთახის კოდზე მოთამაშეებს შორის შეტყობინებებს გადასცემს. ასატვირთად: `server/deploy.sh`. ატვირთვის შემდეგ მიღებული მისამართი `index.html`-ში `SERVER` ცვლადში უნდა ჩაიწეროს. თუ `SERVER` ცარიელია, თამაში საჯარო MQTT სერვერებს იყენებს.
