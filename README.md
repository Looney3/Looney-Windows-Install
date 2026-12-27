# Looney Windows Install

A black and silver look for **Windows 11**, with a new bar at the top, a new launcher, black and white anime art, new mouse pointers, new sounds and gaming tweaks.
Made so anyone can install it. **You only need to double-click one file.** One more double-click undoes it.

![The launcher](pictures/launcher.png)

## Which guide do I need?

| I want to... | Go to |
|---|---|
| Put the theme on the PC I use now | [**Guide A: install the theme**](#guide-a-install-the-theme) (start here if you are not sure) |
| Erase a PC and put on a fresh Windows 11 with the theme | [**Guide B: fresh Windows from a USB stick**](#guide-b-fresh-windows-from-a-usb-stick) |
| Go back to normal Windows | [**Undo**](#undo-go-back-to-normal-windows) |
| Fix something | [**Help, something went wrong**](#help-something-went-wrong) |

---

## Guide A: install the theme

**You need:** Windows 11, internet, and a normal Intel or AMD PC. Your files, games and programs stay.

### 1. Download it
1. At the top of this page, click the green **Code** button.
2. Click **Download ZIP**.
3. Wait until the download is done.

### 2. Unpack it (do not skip this!)
1. Open your **Downloads** folder.
2. **Right-click** the file `Looney-Windows-Install-main.zip`.
3. Click **Extract All...**, then click **Extract**.
4. A new folder opens. Open the folder inside it until you see **Install.cmd**.

### 3. Install it
1. Save your work and close your games.
2. Double-click **Install.cmd**.
   - If a blue box says *"Windows protected your PC"*: this is normal for small free projects that are not signed. If you downloaded it from **this page**, click **More info**, then **Run anyway**. If you got it anywhere else, do not run it.
3. A black window opens. Type **Y** and press **Enter**.

![The installer asking to start](pictures/installer-start.png)

4. If Windows asks *"Do you want to allow this app to make changes?"*, click **Yes**. That is Microsoft's .NET or Visual C++ being installed.
5. It asks three small questions. Type **Y** or **N** and press **Enter**:
   - **Mouse acceleration off?** Good for shooters. Not sure? Type **N**.
   - **Gaming and speed tweaks?** Recommended: type **Y**, then click **Yes** when Windows asks.
   - **Remove preinstalled apps?** Takes out Solitaire, News, Clipchamp and similar. Not sure? Type **N**.
6. **Extra apps:** type the numbers you want, or just press **Enter** for none.

![Choosing extra apps](pictures/installer-apps.png)

7. When you see **ALL DONE**, press any key and **restart your PC**.

![All done](pictures/installer-done.png)

**That's it.** Press the **Windows key** to open the launcher.

> **Want to look first?** Double-click **Preview (changes nothing).cmd**. It shows every step and changes nothing.

---

## What it looks like

**The bar at the top** (your open apps on the left, PC health, sound and power on the right)

![The bar](pictures/bar.png)

**The launcher** (press the Windows key, then just start typing)

![Launcher tools page](pictures/launcher-tools.png)

| Calendar (click the clock) | Power (click the power sign) |
|---|---|
| ![Calendar](pictures/calendar.png) | ![Power](pictures/power.png) |

| Background apps (click the small arrow) | Wallpaper |
|---|---|
| ![Background apps](pictures/background-apps.png) | ![Wallpaper](pictures/wallpaper.png) |

**Mouse pointers**

![Mouse pointers](pictures/cursors.png)

The pictures use sample apps and made-up numbers. Press **Ctrl + G** in the launcher for other girls.

### Handy keys

| Press | What happens |
|---|---|
| **Windows key** | Opens the launcher. Type to search apps, files and settings |
| **Alt + Tab** | Switch between windows |
| **Windows + V** | Things you copied before |
| **Windows + .** | Emoji |
| **Windows + /** | Shows all the keys |
| **Esc** | Closes what is open |

---

## Guide B: fresh Windows from a USB stick

> ### STOP and read this
> A fresh Windows **erases the drive you choose**. Copy your photos, documents and saves to another drive or the cloud **first**.
> The USB stick is erased too.

**You need:** a USB stick with **8 GB or more**, a working Windows PC, internet, and about an hour.

### 1. Make a Windows stick (Microsoft's own tool)
1. Go to **https://www.microsoft.com/software-download/windows11**
2. Under *Create Windows 11 Installation Media*, click **Download Now** and open the file.
3. Click **Accept**, then **Next**. Choose **USB flash drive**, then **Next**.
4. Choose your stick, click **Next**, and wait until it says the stick is ready.

### 2. Put the theme on the stick
1. Do steps 1 and 2 of [Guide A](#guide-a-install-the-theme) (download and unpack).
2. Open the **USB** folder and double-click **Make USB ready.cmd**.
3. Type a **user name** (like `Alex`) and a **PC name** (like `ALEX-PC`).
4. Wait for **DONE**. This step does not erase anything.

### 3. Start the PC from the stick
1. Put the stick in the PC you want to reinstall. If you can, plug in a network cable.
2. Turn the PC off, then on again, and keep tapping the **boot menu key**:

| PC or motherboard | Key |
|---|---|
| ASUS | F8 (laptops: Esc) |
| MSI | F11 |
| Gigabyte | F12 |
| ASRock | F11 |
| Dell, Lenovo | F12 |
| HP | F9 (or Esc, then F9) |
| Acer | F12 |

3. Choose your **USB stick** in the list and press **Enter**.

### 4. Install Windows
1. Choose your language and keyboard and click **Next**.
2. Choose **Install Windows 11**, tick the box, click **Next**.
3. If it asks for a key and this PC had Windows 11 before, click **I don't have a product key**. Choose the same edition you had (most people: **Home**).
4. **Choose the drive carefully.** Look at the **size** to find the right one. If you have a second drive with games or files, **do not touch it**. Not sure? Stop here and ask someone.
5. The PC restarts a few times. When it restarts the first time, do not press any key, so it does not start from the stick again.

### 5. Finish
1. Click your user name. Connect to the internet if it asks.
2. The black window of the theme opens by itself. Follow **step 3 of Guide A**.
   - It did not open? Open the stick, then the folder **Looney-Windows-Install**, and double-click **Install.cmd**.
3. **Set a password:** Settings > Accounts > Sign-in options.
4. Run **Settings > Windows Update** until nothing is left. This also gets your drivers.
5. When everything works, take the stick out.

---

## Undo: go back to normal Windows

1. Double-click **Undo Looney Windows** on your desktop (or **Undo.cmd** in the folder).
2. Type **Y** and press **Enter**.
3. Restart the PC.

Your old wallpaper, colours, pointer, sounds and settings come back, and the normal taskbar too. If you said yes to the gaming tweaks, Windows asks for permission once more: click **Yes**.
Apps you picked, .NET and Visual C++ stay. You can remove them in **Settings > Apps**.

---

## Help, something went wrong

| Problem | Do this |
|---|---|
| "Files are missing" | You ran it inside the ZIP. Right-click the ZIP, **Extract All**, and run **Install.cmd** from the new folder |
| "winget is missing" | Open the **Microsoft Store**, search **App Installer**, click **Update**. Run **Install.cmd** again |
| ".NET 10 did not install" | Check your internet, restart, run **Install.cmd** again. It is safe to run it more than once |
| "There is already a folder ... Nocturne" | You already have a folder with that name in your user folder. Rename it, then try again |
| The bar is gone or frozen | Press **Ctrl + Shift + Esc**, click **Run new task**, type `%USERPROFILE%\Nocturne\app\Nocturne.exe`, press Enter |
| The Windows taskbar is missing after Undo | Restart the PC |
| The stick is not in the boot menu | Try another USB port, straight on the PC. Then make the stick again |
| Edge says "Managed by your organization" | Normal. It comes from the tweak that turns off promos in Edge. Undo removes it |
| I do not want the anime pictures | Close the bar, delete the folder `%USERPROFILE%\Nocturne\app\art`, restart the PC |
| Windows Setup shows no drive | Your PC needs a storage driver. Look on the PC maker's website for "Intel RST driver" |

Still stuck? Click **Issues** at the top of this page, then **New issue**. Write what you clicked and what the window said. Do not post passwords or private pictures.

---

## What exactly does it change?

Everything is for your user only, and **the old value is saved before every change**.

- **Look:** dark mode, silver accent colour, wallpaper, mouse pointers, sounds
- **Bar:** the program *Nocturne* starts with Windows and hides the normal taskbar
- **Games:** Game Mode on, background game recording off, no Game Bar pop-ups
- **Quiet and private:** Windows tips and ads off, no web results in Windows search, less tracking
- **Faster:** quicker menus and keyboard, no see-through effects
- **Files:** file endings are shown (`photo.jpg` instead of `photo`)
- **Only if you say yes:**
  - mouse acceleration off
  - gaming and speed tweaks for the whole PC: more CPU time for games, High performance power plan (not on laptops), Fast Startup off, usage reports to Microsoft off, no promos in Edge and search
  - preinstalled apps removed (Undo does not bring these back, the Microsoft Store does)
  - extra apps

**It does not** turn off your antivirus, firewall, Windows Update or security prompts, and it does not touch your files, drivers, games or anti-cheat.

Theme files go to `%USERPROFILE%\Nocturne`, the saved old settings to `%LOCALAPPDATA%\LooneyWindowsInstall`. Extra apps come from winget, Microsoft's own app installer.

The anime pictures belong to their owners, see [CREDITS.md](CREDITS.md).

This is a hobby project and comes without a guarantee. Back up important files first.
