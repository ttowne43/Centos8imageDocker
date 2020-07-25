FROM local/c7-systemd
RUN yum -y install openssh-server; yum clean all; systemctl enable sshd.service
EXPOSE 22
CMD ["/usr/sbin/init"]
