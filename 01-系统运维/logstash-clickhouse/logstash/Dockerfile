ARG ELK_VERSION
FROM docker.elastic.co/logstash/logstash:${ELK_VERSION}

ADD ./logstash/pipeline/logstash.conf /usr/share/logstash/pipeline/logstash.conf
ADD ./logstash/config/logstash.yml /usr/share/logstash/config/logstash.yml