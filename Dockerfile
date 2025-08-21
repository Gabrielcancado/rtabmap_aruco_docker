FROM ros:noetic-ros-base

ENV DEBIAN_FRONTEND=noninteractive

# --- Dependências do sistema e do ROS ---
RUN apt-get update && apt-get install -y \
    ros-noetic-rqt-image-view \
    ros-noetic-usb-cam \
    ros-noetic-rviz \
    ros-noetic-rqt-graph \
    ros-noetic-rqt-topic \
    python3-rosdep \
    python3-catkin-tools \
    python3-pip \
    git \
    build-essential \
    cmake \
    libopencv-dev \
    ros-noetic-tf \
    ros-noetic-cv-bridge \
    ros-noetic-image-transport \
    ros-noetic-camera-calibration \
    ros-noetic-image-pipeline \
    ros-noetic-fiducial-msgs \
    && rosdep update

# --- Cria o workspace ---
RUN mkdir -p /ros_ws/src
WORKDIR /ros_ws/src

# --- Clona o RTAB-Map core ---
RUN git clone https://github.com/introlab/rtabmap.git && \
    cd rtabmap && git checkout master

# --- Clona o wrapper ROS ---
RUN git clone https://github.com/introlab/rtabmap_ros.git && \
    cd rtabmap_ros && git checkout noetic-devel

# --- Instala dependências ---
WORKDIR /ros_ws
RUN rosdep install --from-paths src --ignore-src -r -y

# --- Compila tudo ---
RUN /bin/bash -c "source /opt/ros/noetic/setup.bash && catkin build"

# --- Sourcing automático ---
RUN echo "source /opt/ros/noetic/setup.bash" >> ~/.bashrc && \
    echo "source /ros_ws/devel/setup.bash" >> ~/.bashrc

WORKDIR /ros_ws
CMD ["bash"]

