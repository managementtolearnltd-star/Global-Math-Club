#!/usr/bin/env python3
"""Upload website/globalmathclub/ to www.wdr-uk.com/globalmathclub/ over encrypted FTP.

Reads WDR_FTP_USERNAME and WDR_FTP_PASSWORD from the environment.
Only writes inside the globalmathclub folder. Never deletes anything.
"""
import ftplib
import os
import ssl
import sys
from pathlib import Path

HOST = os.environ.get("WDR_FTP_HOST", "ftp.fasthosts.co.uk")
PORT = int(os.environ.get("WDR_FTP_PORT", "21"))
FOLDER = "globalmathclub"
SOURCE = Path(__file__).resolve().parent.parent / "website" / FOLDER


def names(ftp):
    try:
        return {n.rsplit("/", 1)[-1] for n in ftp.nlst()}
    except ftplib.error_perm as e:
        if str(e).startswith("550"):  # some servers answer 550 for an empty folder
            return set()
        raise


def main():
    ftp = ftplib.FTP_TLS(context=ssl.create_default_context(cafile=os.environ.get("WDR_FTP_CA")), timeout=60)
    ftp.connect(HOST, PORT)
    ftp.login(os.environ["WDR_FTP_USERNAME"], os.environ["WDR_FTP_PASSWORD"])
    ftp.prot_p()

    # The website lives in htdocs. The FTP user may start above it or inside it.
    top = names(ftp)
    htdocs = next((n for n in top if n.lower() == "htdocs"), None)
    if htdocs:
        ftp.cwd(htdocs)
    elif "index.html" not in top:
        sys.exit("Stopped: could not find the website's main folder, so nothing was uploaded.")

    if FOLDER not in names(ftp):
        ftp.mkd(FOLDER)
    ftp.cwd(FOLDER)
    for path in sorted(p for p in SOURCE.iterdir() if p.is_file()):
        with path.open("rb") as f:
            ftp.storbinary(f"STOR {path.name}", f)
        print(f"Uploaded {FOLDER}/{path.name}")
    ftp.quit()


if __name__ == "__main__":
    main()
