# 🦈 GreatMaw
**The Chess Engine for Dev Noobs.** GreatMaw is a simple, UCI-compliant chess engine written in **Haxe**. It’s designed to be the perfect "starter kit" for anyone who wants to learn how chess engines communicate with GUIs without getting bogged down in complex boilerplate code.

Current Version: **v1.0 (Random Mover)**

---

## 🚀 Getting Started

### Prerequisites
1. Download and install [Haxe](https://haxe.org/download/).
2. Open your terminal/command prompt and install the C++ connector:
   ```bash
   haxelib install hxcpp
   ```

### Installation & Compiling
1. Click the green **Code** button and select **Download ZIP.**
2. Extract the files to a folder on your computer.
3. Open your terminal in that folder and run:
   ```bash
   haxe -main Main -cpp build
   ```
4. Once finished, navigate to the new `/build` folder. Your engine is `Main.exe`!

# 📥 **Using the Engine**
You can load `Main.exe` into any UCI-compatible Chess GUI, such as:
* **En Croissant** (Recommended for beginners)
* **Arena Chess GUI**
* **BanksiaGUI**

# 🧠 **Make it Smarter**
GreatMaw currently chooses moves at random. Want to make it a Grandmaster? Go into the code and start coding your evaluation functions!
