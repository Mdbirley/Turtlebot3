
# Turtlebot3

## Install


### PC

Install basic ROS2:
**[Remote PC]**
```bash
sudo apt -y install git
git clone http://github.com/MilosSubotic/install_everything
pushd install_everything/
./install_ros2.sh
popd

```

Install more stuff:
**[Remote PC]**
```bash
sudo usermod -a -G dialout $USER
sudo apt -y install \
    ros-jazzy-turtlebot3-* \
    ros-jazzy-cartographer \
    ros-jazzy-cartographer-ros \
    ros-jazzy-nav2-bringup
```


**[Remote PC]**
```bash
cat >> ~/.profile << EOF
source /opt/ros/jazzy/setup.bash
export ROS_DOMAIN_ID=30 #TURTLEBOT3
#export RMW_IMPLEMENTATION=rmw_fastrtps_cpp #TODO What this means and is it really needed?
export TURTLEBOT3_MODEL=waffle_pi
EOF
```


### Update FW
Connect OpenCR board to PC and run:
**[Remote PC]**
```bash
wget https://github.com/ROBOTIS-GIT/OpenCR-Binaries/raw/master/turtlebot3/ROS2/latest/opencr_update.tar.bz2
tar -xvf opencr_update.tar.bz2
cd ./opencr_update
#./opencr_ld_shell_x86
OPENCR_PORT=/dev/ttyACM0 
OPENCR_MODEL=waffle
./update.sh $OPENCR_PORT $OPENCR_MODEL.opencr
```

### SBC

Install basic ROS2:
**[SBC]**
```bash
sudo apt -y install git
git clone http://github.com/MilosSubotic/install_everything
pushd install_everything/
./install_ros2.sh
popd

```

Install more stuff:
**[SBC]**
```bash
sudo apt -y install openssh-server
sudo usermod -a -G dialout $USER
sudo apt -y install ros-jazzy-turtlebot3-*
```
Slamtech RPLIDAR support:
**[SBC]**
```bash
sudo apt -y install ros-jazzy-rplidar-ros
```

Compile stuff:
**[SBC]**
```bash
sudo apt -y install python3-argcomplete python3-colcon-common-extensions libboost-system-dev build-essential ros-jazzy-hls-lfcd-lds-driver ros-jazzy-turtlebot3-msgs ros-jazzy-dynamixel-sdk libudev-dev
source /opt/ros/jazzy/setup.bash

mkdir -p ~/turtlebot3_ws/src && cd ~/turtlebot3_ws/src
git clone -b jazzy https://github.com/ROBOTIS-GIT/turtlebot3.git
cd ~/turtlebot3_ws/src/turtlebot3
rm -r turtlebot3_cartographer turtlebot3_navigation2
cd ~/turtlebot3_ws/
colcon build --symlink-install
```

Not sure if really need this.
```bash
sudo cp `ros2 pkg prefix turtlebot3_bringup`/share/turtlebot3_bringup/script/99-turtlebot3-cdc.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
sudo udevadm trigger
```

Patch launch for Slamtech RPLIDAR A1 lidar:
**[SBC]**
```bash
cd ~
git clone https://github.com/Mdbirley/mybot
cp ~/mybot/turtlebot3_ws/patch/robot.launch.py ~/turtlebot3_ws/src/turtlebot3/turtlebot3_bringup/launch/
```

Need to compile this because joypad:
**[SBC]**
```bash
sudo apt -y install libserial-dev
cd ~/mybot/mybot_ws
colcon build --symlink-install --packages-select mybot_utils mybot_teleop mybot_description mybot_node mybot_bringup
```


**[SBC]**
```bash
cat >> ~/.profile << EOF
source /opt/ros/jazzy/setup.bash
source ~/turtlebot3_ws/install/setup.sh
source ~/mybot/mybot_ws/install/setup.sh
export ROS_DOMAIN_ID=30 #TURTLEBOT3
#export RMW_IMPLEMENTATION=rmw_fastrtps_cpp #TODO What this means and is it really needed?
export TURTLEBOT3_MODEL=waffle_pi
EOF
```



## Usage

On PC connect to remotely to SBC:
**[Remote PC Terminal 0]**
```bash
# Connect to SBC.
ssh max@max-tb3.local
```

and then run controlling and sensor nodes on SBC. 
**[SBC] Terminal 0**
```bash
ros2 launch turtlebot3_bringup robot.launch.py
```

**[SBC] Terminal 1**
```bash
ros2 launch teleop_twist_joy teleop-launch.py publish_stamped_twist:=true config_filepath:=`ros2 pkg prefix --share mybot_teleop`/config/sony.config.yaml
```

To make a map run cartographer:
**[Remote PC Terminal 1]**
```bash
# Make a map.
ros2 launch turtlebot3_cartographer cartographer.launch.py
```
and after some driving around save the map
**[Remote PC Terminal 2]**
```bash
# Save the map.
ros2 run nav2_map_server map_saver_cli -f ~/maps/garage
```
after saving map you can close cartographer.

To navigate with saved map run navigation:
**[Remote PC Terminal 1]**
```bash
# Navigate.
ros2 launch turtlebot3_navigation2 navigation2.launch.py map:=$HOME/maps/garage.yaml
```

################################ 

