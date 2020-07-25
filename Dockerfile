# Use the official image as a parent image
#docker image build -t centos7image .
#docker run -d -v /sys/fs/cgroup:/sys/fs/cgroup:ro -v /tmp/$(mktemp -d):/run -p 2222:22 centos7image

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

USER root
ENV container docker
RUN (cd /lib/systemd/system/sysinit.target.wants/; for i in *; do [ $i == \
systemd-tmpfiles-setup.service ] || rm -f $i; done); \
#rm -f /lib/systemd/system/multi-user.target.wants/*;\
rm -f /etc/systemd/system/*.wants/*;\
rm -f /lib/systemd/system/local-fs.target.wants/*; \
rm -f /lib/systemd/system/sockets.target.wants/*udev*; \
rm -f /lib/systemd/system/sockets.target.wants/*initctl*; \
rm -f /lib/systemd/system/basic.target.wants/*;\
rm -f /lib/systemd/system/anaconda.target.wants/*;
VOLUME [ "/sys/fs/cgroup" ]
RUN yum -y install openssh-server; yum clean all; systemctl enable sshd.service
#RUN systemctl enable systemd-user-sessions.service && ln -s /usr/lib/systemd/system/systemd-user-sessions.service /etc/systemd/system/default.target.wants/systemd-user-sessions.service
EXPOSE 22
#RUN rm -rf /run/nologin
CMD ["/usr/sbin/init"]


