#!/bin/bash

exit 0

##############################################################################
# Install

sudo apt -y install ros-jazzy-turtlebot3*


##############################################################################
#T1
source /opt/ros/jazzy/setup.bash

export TURTLEBOT3_MODEL=waffle
#ros2 launch turtlebot3_gazebo empty_world.launch.py
#ros2 launch turtlebot3_gazebo turtlebot3_world.launch.py

ros2 launch turtlebot3_bringup robot.launch.py

##############################################################################
#T2
source /opt/ros/jazzy/setup.bash
#ros2 launch teleop_twist_joy teleop-launch.py joy_config:=xbox
ros2 launch teleop_twist_joy teleop-launch.py publish_stamped_twist:=true config_filepath:=`ros2 pkg prefix --share mybot_teleop`/config/sony.config.yaml

# Or:

export TURTLEBOT3_MODEL=waffle
ros2 run turtlebot3_teleop teleop_keyboard

# Or:

# Jazzy
function drive_turn() {
    ros2 topic pub --rate 10 /cmd_vel geometry_msgs/msg/TwistStamped "
header:
  stamp: now
  frame_id: nav
twist:
  linear:
    x: $1
    y: 0.0
    z: 0.0
  angular:
    x: 0.0
    y: 0.0
    z: $2
"
}

# Humble
function drive_turn() {
    ros2 topic pub --rate 10 /cmd_vel geometry_msgs/msg/Twist "
linear:
  x: $1
  y: 0.0
  z: 0.0
angular:
  x: 0.0
  y: 0.0
  z: $2
"
}


# WARNING: cannot give him 1.0
# Forward
drive_turn 0.1 0

##############################################################################
#T3

source /opt/ros/jazzy/setup.bash
export TURTLEBOT3_MODEL=waffle

ros2 launch turtlebot3_cartographer cartographer.launch.py use_sim_time:=True

##############################################################################
#T3
source /opt/ros/jazzy/setup.bash

# No odom error and model is nice.
ros2 launch turtlebot3_bringup rviz2.launch.py

##############################################################################
#T4
source /opt/ros/jazzy/setup.bash

ros2 topic info /cmd_vel
ros2 topic echo /odom
ros2 topic echo /tf

ros2 topic echo /cmd_vel

rqt
# TODO Plugins -> Topics -> Topics monitor
