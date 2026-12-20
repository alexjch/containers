podman run -d --name jenkins \                                                                                          
        --network jenkins-net \                                                                                             
        -p 8080:8080 \                                                                                            
        -v jenkins-home:/var/lib/jenkins \                                                                                  
        jenkins:latest 
