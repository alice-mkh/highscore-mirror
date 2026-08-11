// This file is part of Highscore. License: GPL-3.0-or-later

#include <glib.h>

#include <vulkan/vulkan.h>

/*
 * Checks if ParaLLEl-RDP can run on this device. Specifically, we're checking:
 *
 * - that we have at least Vulkan 1.3 in the driver
 * - that our chosen GPU supports at least Vulkan 1.1
 * - that our chosen GPU has storageBuffer8BitAccess
 * - that our chosen GPU has storageBuffer16BitAccess
 * - that our chosen GPU has the VK_EXT_external_memory_host extension
 *
 * ParaLLEl-RDP does a few more checks, but this should cover the majority of
 * the cases.
 *
 * Some of the logic was copied from ParaLLEl-RDP, license: MIT
 */

static guint
get_gpu_score (VkPhysicalDeviceType device_type)
{
  switch (device_type) {
  case VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU:
    return 3;
  case VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU:
    return 2;
  case VK_PHYSICAL_DEVICE_TYPE_CPU:
    return 1;
  default:
    return 0;
  }
}

static VkPhysicalDevice
find_physical_device (VkInstance instance)
{
  g_autofree VkPhysicalDevice *devices = NULL;
  guint32 n_devices = 0;
  VkResult res;
  guint max_score = 0;
  VkPhysicalDevice ret = VK_NULL_HANDLE;
  int i;

  res = vkEnumeratePhysicalDevices (instance, &n_devices, NULL);
  if (res != VK_SUCCESS) {
    g_debug ("Failed to count physical devices: %d", res);
    return VK_NULL_HANDLE;
  }

  g_debug ("Found %u physical devices", n_devices);

  devices = g_new0 (VkPhysicalDevice, n_devices);

  res = vkEnumeratePhysicalDevices (instance, &n_devices, devices);
  if (res != VK_SUCCESS) {
    g_debug ("Failed to enumerate physical devices: %d", res);
    return VK_NULL_HANDLE;
  }

  for (i = n_devices - 1; i >= 0; i--) {
    VkPhysicalDevice device = devices[i];
    VkPhysicalDeviceProperties properties = {};
    guint score;

    vkGetPhysicalDeviceProperties (device, &properties);

    if (properties.apiVersion < VK_API_VERSION_1_1) {
      g_debug ("Device %d has too old Vulkan version: %u, required %u",
               i, properties.apiVersion, VK_API_VERSION_1_1);
      continue;
    }

    if (properties.limits.maxUniformBufferRange < (1 << 16)) {
      g_debug ("Device %d doesn't support 64K uniform buffers", i);
      continue;
    }

    score = get_gpu_score (properties.deviceType);

    if (score >= max_score) {
      max_score = score;
      ret = device;
      g_debug ("Selected device %u (score %u)", i, score);
    }
  }

  return ret;
}

typedef enum {
  HIGHSCORE_NINTENDO_64_VULKAN_LLE_RECOMMENDED,
  HIGHSCORE_NINTENDO_64_VULKAN_LLE_SUPPORTED,
  HIGHSCORE_NINTENDO_64_VULKAN_LLE_NOT_SUPPORTED,
} HighscoreNintendo64VulkanLLESupport;

HighscoreNintendo64VulkanLLESupport
highscore_nintendo_64_vulkan_check_lle_support (void)
{
  VkInstance instance = VK_NULL_HANDLE;
  VkApplicationInfo app_info = {};
  VkInstanceCreateInfo create_info = {};
  VkPhysicalDeviceFeatures2 features = {};
  VkPhysicalDeviceVulkan11Features vk11_features = {};
  VkPhysicalDeviceVulkan12Features vk12_features = {};
  VkPhysicalDevice physical_device = VK_NULL_HANDLE;
  VkResult res;
  guint32 n_extension_properties;
  g_autofree VkExtensionProperties *extension_properties = NULL;
  gboolean supports_external_memory_host = FALSE;
  guint i;

  g_debug ("Starting Vulkan check");

  app_info.sType = VK_STRUCTURE_TYPE_APPLICATION_INFO;
  app_info.pApplicationName = "Highscore";
  app_info.applicationVersion = VK_MAKE_VERSION(1, 0, 0);
  app_info.pEngineName = NULL;
  app_info.engineVersion = VK_MAKE_VERSION(1, 0, 0);
  app_info.apiVersion = VK_API_VERSION_1_3;

  create_info.sType = VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO;
  create_info.pNext = NULL;
  create_info.flags = 0;
  create_info.pApplicationInfo = &app_info;
  create_info.enabledLayerCount = 0;
  create_info.ppEnabledLayerNames = NULL;
  create_info.enabledExtensionCount = 0;
  create_info.ppEnabledExtensionNames = NULL;

  res = vkCreateInstance (&create_info, NULL, &instance);
  if (res != VK_SUCCESS) {
    g_debug ("Failed to create instance: %d", res);
    return HIGHSCORE_NINTENDO_64_VULKAN_LLE_NOT_SUPPORTED;
  }

  physical_device = find_physical_device (instance);

  if (physical_device == VK_NULL_HANDLE) {
    g_debug ("Failed to find a suitable physical device");
    return HIGHSCORE_NINTENDO_64_VULKAN_LLE_NOT_SUPPORTED;
  }

  features.pNext = &vk11_features;
  vk11_features.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES;
  vk11_features.pNext = &vk12_features;
  vk12_features.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES;

  vkGetPhysicalDeviceFeatures2 (physical_device, &features);

  if (!vk11_features.storageBuffer16BitAccess) {
    g_debug ("Device doesn't support storageBuffer16BitAccess");
    return HIGHSCORE_NINTENDO_64_VULKAN_LLE_NOT_SUPPORTED;
  }

  if (!vk12_features.storageBuffer8BitAccess) {
    g_debug ("Device doesn't support storageBuffer8BitAccess");
    return HIGHSCORE_NINTENDO_64_VULKAN_LLE_NOT_SUPPORTED;
  }

  res = vkEnumerateDeviceExtensionProperties (physical_device,
                                              NULL,
                                              &n_extension_properties,
                                              NULL);
  if (res != VK_SUCCESS) {
    g_debug ("Failed to count device extension properties: %d", res);
    return HIGHSCORE_NINTENDO_64_VULKAN_LLE_NOT_SUPPORTED;
  }

  extension_properties = g_new0 (VkExtensionProperties, n_extension_properties);

  res = vkEnumerateDeviceExtensionProperties (physical_device,
                                              NULL,
                                              &n_extension_properties,
                                              extension_properties);
  if (res != VK_SUCCESS) {
    g_debug ("Failed to enumerate device extension properties: %d", res);
    return HIGHSCORE_NINTENDO_64_VULKAN_LLE_NOT_SUPPORTED;
  }

  g_debug ("Found %u device extension properties", n_extension_properties);

  for (i = 0; i < n_extension_properties; i++) {
    VkExtensionProperties *prop = &extension_properties[i];

    if (!strcmp (prop->extensionName, "VK_EXT_external_memory_host")) {
      supports_external_memory_host = TRUE;
      break;
    }
  }

  if (!supports_external_memory_host) {
    g_debug ("Device doesn't support VK_EXT_external_memory_host");
    return HIGHSCORE_NINTENDO_64_VULKAN_LLE_SUPPORTED;
  }

  g_debug ("Vulkan check successful!");

  return HIGHSCORE_NINTENDO_64_VULKAN_LLE_RECOMMENDED;
}
