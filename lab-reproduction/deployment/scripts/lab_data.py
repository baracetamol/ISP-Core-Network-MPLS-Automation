"""Fixed addresses for the isolated V3.0 reference lab."""
HOSTS = {"BGP-EDGE":"10.255.0.5","BGP-EDGE2":"10.100.0.5","P1":"10.255.0.1","P2":"10.255.0.2","PE1":"10.255.0.3","PE2":"10.255.0.4","NOC-RTR":"10.100.0.2",
         "CE1":"172.16.0.2","CE2":"172.16.0.6","CE3":"172.16.0.10","CE4":"172.16.0.14"}
EXPECTED = {h:dict(bgp=b,ospf=o,ldp=o) for h,b,o in [
    ("BGP-EDGE",4,2),("BGP-EDGE2",4,2),("P1",None,5),("P2",None,5),("PE1",3,2),("PE2",3,2)]}
KEYS = {"bgp":"isp.bgp.established","ospf":"isp.ospf.full","ldp":"isp.ldp.operational"}
