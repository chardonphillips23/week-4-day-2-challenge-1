# AWS VPC components

We will create both a default VPC and a custom VPC so that we can contrast and compare both approaches.

## Creating default VPC

Let's start by creating a default VPC. Most likely you will have a default VPC already so if you want to perform this assignment then you will have to delete the default VPC and then recreate. You can skip this if you have already done this or followed the lesson properly.

1. Delete the current VPC. You may have to delete all the resources if already created. 
2. Now go the VPC console and create a default VPC.

## Creating a custom VPC

Let's now manually craete a custom VPC for hosting the [Dojo Jump app](https://github.com/codeplatoon-devops/dojo-jump).

1. Create a VPC with one public subnet and one private.
2. Create the necessary router, routing table and internet gateway
3. Create an EC2 server in public subnet. Install apache webserver in it
4. Launch dojo-jump game in it and attach correct security group. And show that it is accessible.
5. Create an EC2 server in private subnet. Launch a server with apache webserver in this private and show it is not  accessible publicly.
6. Explain the reason for scenario 4 and 5.

## Deliverables

Your pull request should have:

- The artifacts this brief calls for (code, configuration, tests, and documentation) on your working branch.

Provide documentation with proof of the following: any AWS console work, running containers, deployed endpoints, or other infrastructure that cannot be represented as plain repository files alone—include evidence your instructor can review (screenshots, logs, or clear verification steps).
