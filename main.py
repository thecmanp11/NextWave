from pipeline import run_pipeline

def main() -> None:
    # local run
    # run_pipeline(download_data=False, local_dump=True)

    # hybrid
    # run_pipeline(download_data=False)

    # prod run
    run_pipeline()
if __name__ == "__main__":
    main()