output "bastion_ip" {
  value = aws_eip.this.public_ip
}
output "ssh_command" {
  value = "ssh -i bastion_ssh_key.pem ubuntu@${aws_eip.this.public_ip}"
}
output "key_name" {
  value = aws_key_pair.kp.key_name
}