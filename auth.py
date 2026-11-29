
import os
import copernicusmarine

def ensure_auth() -> None:
    user = os.getenv("COPERNICUSMARINE_SERVICE_USERNAME")
    pwd = os.getenv("COPERNICUSMARINE_SERVICE_PASSWORD")
    if user and pwd:
        copernicusmarine.login(username=user, password=pwd, check_credentials_valid=False)
    else:
        copernicusmarine.login()