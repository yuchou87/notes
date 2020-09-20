ARG ELK_VERSION
FROM docker.elastic.co/logstash/logstash:${ELK_VERSION}

ADD ./pipeline/logstash.conf /usr/share/logstash/pipeline/logstash.conf
ADD ./config/logstash.yml /usr/share/logstash/config/logstash.yml