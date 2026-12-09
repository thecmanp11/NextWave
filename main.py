from pipeline import run_pipeline

def main() -> None:
    # local run
    # run_pipeline(download_data=False, local_dump=True)

    # hybrid - TEST RUN - download data, but don't write to firestore
    run_pipeline(local_dump=True)

    # hybrid. - RERUN - don't download data, but write to firestore
    # run_pipeline(download_data=False)

    # prod run
    # run_pipeline()
if __name__ == "__main__":
    main()