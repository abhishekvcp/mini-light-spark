
###### --- STAGE 1: spark-base (The Slim Foundation) ---

# Used by: Master and Worker
#FROM bitnami/spark:3.5.0 AS spark-base
#FROM bitnami/spark:3.5.0 AS spark-base
#FROM bitnami/spark:3.5 AS spark-base
FROM bitnamilegacy/spark:3.5.0 AS spark-base
USER root

# Add only the JARs and spark-defaults (needed by everyone)
#ADD https://repo1.maven.org/maven2/io/delta/delta-spark_2.12/3.1.0/delta-spark_2.12-3.1.0.jar /opt/bitnami/spark/jars/
#ADD https://repo1.maven.org/maven2/io/delta/delta-storage/3.1.0/delta-storage-3.1.0.jar /opt/bitnami/spark/jars/
#ADD https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-aws/3.3.4/hadoop-aws-3.3.4.jar /opt/bitnami/spark/jars/
#ADD https://repo1.maven.org/maven2/com/amazonaws/aws-java-sdk-bundle/1.12.262/aws-java-sdk-bundle-1.12.262.jar /opt/bitnami/spark/jars/

#COPY spark-defaults.conf /opt/bitnami/spark/conf/spark-defaults.conf lets pass all arguments from program or yaml file

#Give read and execute permission to all users on all jar files 
RUN chmod 644 /opt/bitnami/spark/jars/*.jar


##### --- STAGE 2: spark-jupyter (The "Heavy" Workspace) ---

# Used by: Jupyter Notebook only
FROM spark-base AS spark-jupyter
USER root

# Install Python packages for Spark Connect, Delta, and MinIO
RUN pip install --no-cache-dir \
    jupyterlab \
    notebook \
    # --- The Spark Connect Stack (CRITICAL for M1) ---
    grpcio \
    grpcio-status \
    protobuf \
    # --- SQL & Analytics ---
    jupysql \
    duckdb-engine \
    pandas \
    pyarrow \
    # --- Spark & Delta Lake ---
    delta-spark==3.2.0 \
    deltalake \
    # --- Storage & Cloud ---
    minio \
    s3fs


# ADD THIS PART:
EXPOSE 8888

USER 1001

# This tells the container to run Jupyter instead of the Spark Master script. Becasue this jupyter is created from spark base
ENTRYPOINT ["jupyter", "lab", "--ip=0.0.0.0", "--no-browser", "--allow-root"]

# Set back to non-root user for security
