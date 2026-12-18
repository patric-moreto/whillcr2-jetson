run () {
        tmux new -d -s "$1" "$2"
        sleep 1
}

LAUNCH_DIR=/root/ros2_ws/launch
CONFIG_DIR=/root/ros2_ws/config

echo "Starting both Unitree L2 LiDARs"
run unilidar_left "ros2 launch '${LAUNCH_DIR}'/left_lidar_launch.py"
run unilidar_right "ros2 launch '${LAUNCH_DIR}'/right_lidar_launch.py"

echo "Starting ZED X Mini"
run zed "ros2 launch zed_wrapper zed_camera.launch.py camera_model:=zedxm"

echo "Starting WHILL CR2 driver"
run whill "ros2 run whill_driver whill --ros-args -p port_name:=/dev/whill"

echo "Starting WHILL CR2 description"
run description "ros2 launch whillcr2_description description.launch.py"

echo "Powering on Whill CR2..."
ros2 service call /whill/set_power_srv whill_msgs/SetPower '{p0: 1}'

echo "Starting joy node"
run joy "ros2 run joy joy_node --ros-args -r /joy:=/whill/controller/joy"

echo "Starting pointcloud merging"
run polka "ros2 launch polka polka.launch.py config_file:='${CONFIG_DIR}'/pointcloud_merge_params.yaml"

echo "Starting SLAM Toolbox"
run slam "ros2 launch slam_toolbox online_async_launch.py slam_params_file:='${CONFIG_DIR}'/mapper_params_online_async.yaml"

#echo "Starting Nav2"
#run nav2 "ros2 launch nav2 '${LAUNCH_DIR}'/?"
