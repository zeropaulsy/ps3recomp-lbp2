# Sourced by run.sh, run_frames.sh and gdb/run_gdb.sh. Not meant to be run on its own.
#
# W is this checkout. Machine-specific settings go in local.env next to this file
# (not tracked), for example:
#   LBP2_ELF=/path/to/your/decrypted/EBOOT.elf
#   BIN=/path/to/build-vk/lbp2_recomp
W=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
[ -f "$W/local.env" ] && . "$W/local.env"
: "${LBP2_ELF:=$W/lbp2.elf}"
export LBP2_WORKSPACE="$W" LBP2_ELF

# The runtime settings LBP2 needs (ps3recomp fork, branch lbp2-fixes). Each one is
# only a default: set a variable before calling to change it, or to empty to unset
# its effect where the runtime treats empty as off. LBP2_NO_DEFAULT_ENV=1 skips all.
# What each does: README.md, "Runtime settings".
if [ -z "$LBP2_NO_DEFAULT_ENV" ]; then
  : "${PAD_SCRIPT=25:0x4000,30:0x4000,35:0x4000}"  # Cross at 25/30/35 s: the boot prompts
  : "${LBP2_SKIP_INTRO=1}"            # START until the level starts: skips the intro movie (lbp2_local.cpp #10)
  : "${PAD_KEYBOARD=full}"            # keyboard (no controller, window focused): WASD/IJKL sticks, arrows d-pad (README)
  : "${PS3RECOMP_ESC_QUIT=0}"         # Esc is circle ("back") in that layout, so it must not close the game
  : "${SPU_INTERP_UNLIFTED=1}"         # interpret runtime-loaded SPU code (FMOD DSP plugins)
  : "${SPU_DMA_REPEAT_EXEMPT=8}"       # never let the repeat watchdog halt SPU image 8
  : "${SPU_WWS_PM_IMAGE=1}"            # the Wws_Job policy module is SPU image 1 in LBP2
  : "${GCM_USER_QUEUE=1}"              # deliver every GCM user command (job-list gates)
  : "${GCM_FIFO_SEGMENT=0x8000}"       # 32 KB command-ring segments, as the SDK's default context
  : "${GCM_SEMA_ACQUIRE=1}"            # the RSX waits on semaphore acquires (SPU-written labels)
  : "${GCM_SEMA_ACQUIRE_MS=2000}"      # ... but gives up after 2 s
  : "${CELL_FIBER_RUN_RETURNS=1}"      # cellFiberPpuRunFibers returns when nothing is runnable
  : "${PS3RECOMP_VK_GUEST_PROGRAMS=1}" # Vulkan build: run the game's own shaders
  : "${SPU_MFC_LOOKUP_CACHE=1}"        # per-thread MFC engine cache: ~19% faster in levels
  : "${VK_DRAW_BATCH=1}"               # Vulkan build: one submission per batch of draws, ~+55% fps
  : "${LBP2_FIFO_SPIN_MAX=4}"          # cap the game's 500 ms RSX-backlog spin (lbp2_local.cpp #11)
  : "${SPU_FLOAT_RZ=1}"                # SPU float ops run natively in round-toward-zero mode (bit-exact)
  : "${LBP2_RSX_POLL_US=250}"         # RSX FIFO poll 250 us, not 4 ms: walking the level +11% fps (no MLAA)
  : "${LBP2_NO_MLAA=1}"               # skip the Edge MLAA SPU pass: +20% fps, no AA/glow (=0 turns MLAA on)
  : "${LBP2_NO_RASTER=1}"             # headless build only: skip the null backend's CPU rasterizer, nothing is shown (=0 keeps it)
  : "${SPU_DMA_DEFER=1}"               # SPU GETs copied at the next channel op, sources prefetched: MAIN lane -2.5% (=0 off)
  : "${PS3RECOMP_SPIRV_CACHE=$W/cache/spirv}"  # Vulkan build: keep translated shaders; a new one costs the RSX thread 10-14 ms (="" off)
  [ -n "$PS3RECOMP_SPIRV_CACHE" ] && mkdir -p "$PS3RECOMP_SPIRV_CACHE"
  : "${PS3RECOMP_VK_PIPELINE_CACHE=$W/cache/vk_pipeline_cache.bin}"  # Vulkan build: driver pipelines kept across runs (="" off)
  export PAD_SCRIPT LBP2_SKIP_INTRO PAD_KEYBOARD PS3RECOMP_ESC_QUIT SPU_INTERP_UNLIFTED SPU_DMA_REPEAT_EXEMPT SPU_WWS_PM_IMAGE GCM_USER_QUEUE \
         GCM_FIFO_SEGMENT GCM_SEMA_ACQUIRE GCM_SEMA_ACQUIRE_MS CELL_FIBER_RUN_RETURNS \
         PS3RECOMP_VK_GUEST_PROGRAMS SPU_MFC_LOOKUP_CACHE VK_DRAW_BATCH LBP2_FIFO_SPIN_MAX \
         SPU_FLOAT_RZ LBP2_RSX_POLL_US LBP2_NO_MLAA LBP2_NO_RASTER SPU_DMA_DEFER PS3RECOMP_SPIRV_CACHE \
         PS3RECOMP_VK_PIPELINE_CACHE
fi
