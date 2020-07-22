# Use the official image as a parent image
FROM centos:centos8
RUN useradd scadmin
WORKDIR /home/scadmin
# Set the working directory
#WORKDIR /var/lib/zabbix/externalscripts

# Copy the file from your host to your current location
#COPY zabbix-key.pub .
#COPY slack.sh /usr/lib/zabbix/alertscripts/
#USER root
# Run the command inside your image filesystem
RUN yum install epel-release -y
RUN yum install python3-pip vim sudo krb5-workstation openssh-clients ansible screen telnet nmap git ansible genisoimage vim cloud-utils-growpart python2-pip bind-utils gzip gawk findutils grep wget unzip openssl pwgen nano util-linux net-snmp -y

COPY *repo /etc/yum.repos.d/
RUN yum install google-cloud-sdk azure-cli -y
RUN echo 'scadmin    ALL=(ALL)     NOPASSWD: ALL' >> /etc/sudoers
RUN yum update -y

USER scadmin
RUN pip3 install boto boto3 awscli py-zabbix zabbix-api netaddr pyvmomi --user
COPY --chown=scadmin .ssh /home/scadmin/.ssh/
COPY --chown=scadmin .aws /home/scadmin/.aws/

WORKDIR /home/scadmin
#RUN ansible-galaxy install andrewrothstein.terraform
RUN wget -q https://releases.hashicorp.com/terraform/0.12.28/terraform_0.12.28_linux_amd64.zip; unzip terraform_0.12.28_linux_amd64.zip; mkdir bin; mv terraform bin
