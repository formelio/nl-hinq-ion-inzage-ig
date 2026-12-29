FROM eclipse-temurin:21-jdk-jammy
LABEL maintainer="roland@headease.nl"

# Install native compilation dependencies.
RUN apt-get update -y && apt-get upgrade -y
RUN apt-get install -y gcc g++ make apt-utils

# Install Node from NodeSource.
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
RUN apt-get install -y nodejs

# Install Jekyll for Ubuntu/Debian: https://jekyllrb.com/docs/installation/ubuntu/
RUN apt-get install -y ruby-full build-essential zlib1g-dev
RUN gem install -N jekyll bundler

# Install the FHIR Shorthand transpiler. Pinned, so that a build does not change without a commit.
ARG SUSHI_VERSION=3.21.1
RUN npm i -g fsh-sushi@${SUSHI_VERSION}

# Install the IG Publisher. Pinned for the same reason. The jar is kept outside /app, because the
# publisher reports scripts and programs inside the IG folder as an error.
# To upgrade, change both values. The checksum is the digest of publisher.jar on the release page:
# https://github.com/HL7/fhir-ig-publisher/releases
ARG PUBLISHER_VERSION=3.0.11
ARG PUBLISHER_SHA256=7aa946c1f0d8c6fd46d7c3ce6b3fdde467f75030334c9191c11d5c4217b1131b
RUN curl -fsSL https://github.com/HL7/fhir-ig-publisher/releases/download/${PUBLISHER_VERSION}/publisher.jar -o /usr/local/lib/publisher.jar \
    && echo "${PUBLISHER_SHA256}  /usr/local/lib/publisher.jar" | sha256sum -c -

RUN mkdir /app
WORKDIR /app

# Note: ig.ini and sushi-config.yaml should be mounted as volumes when running the container
# This allows for configuration changes without rebuilding the image

# Render without terminology validation when the terminology server is not reachable.
CMD ["sh", "-c", "curl -sSf http://tx.fhir.org > /dev/null || TX='-tx n/a'; exec java -Dfile.encoding=UTF-8 -jar /usr/local/lib/publisher.jar -ig . $TX"]
