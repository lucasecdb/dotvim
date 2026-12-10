local jdtls = require 'jdtls'

local options = require 'l.lsp.options'

local home_dir = os.getenv 'HOME'

local java_home = os.getenv 'JAVA_HOME'

local sdkman_java_dir = home_dir .. '/.sdkman/candidates/java'

local function find_jdk(major)
  local candidates = vim.fn.glob(sdkman_java_dir .. '/' .. major .. '*', true, true)
  table.sort(candidates)
  return candidates[#candidates]
end

local jdtls_java_home = find_jdk(25) or java_home

local local_lombok = vim.fn.expand '$MASON/share/jdtls/lombok.jar'

local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ':p:h:t')
local workspace_dir = home_dir .. '/.workspace/' .. project_name

vim.fn.mkdir(workspace_dir, 'p')

local bundles = {}

vim.list_extend(bundles, vim.fn.globpath('$MASON/share/vscode-java-decompiler/bundles', '*.jar', true, true))

vim.list_extend(bundles, vim.fn.globpath('$MASON/share/java-debug-adapter', '*.jar', true, true))

vim.list_extend(bundles, vim.fn.globpath('$MASON/share/java-test', 'com.microsoft.java.test.plugin-*.jar', true, true))

return {
  cmd = {
    'jdtls',
    '--jvm-arg=-javaagent:' .. local_lombok,
    '-data',
    workspace_dir,
  },

  cmd_env = { JAVA_HOME = jdtls_java_home },

  filetypes = { 'java' },

  root_markers = { 'gradlew', '.git', 'mvnw', 'settings.gradle' },

  settings = {
    java = {
      home = java_home,
      format = {
        enabled = false,
      },
      settings = {
        url = home_dir .. '/.vim/jdt.prefs',
      },
      import = {
        gradle = {
          arguments = { '--no-parallel' },
          wrapper = {
            enabled = false,
          },
          version = '8.14',
          java = {
            home = java_home,
          },
        },
      },
      configuration = {
        runtimes = {
          {
            name = 'JavaSE-21',
            path = find_jdk(21) or java_home,
          },
        },
      },
    },
  },

  init_options = {
    bundles = bundles,
    settings = {
      java = {
        imports = {
          gradle = {
            wrapper = {
              checksums = {
                { sha256 = '238e777fcddd7e34f9708186085def2abd6e08e658505b38718d79d74c21abd5', allowed = true },
                { sha256 = '3b8a25775a69158b5ad2b1d17a80a88dc7b40a352a73eb27d06c612a7ce68e98', allowed = true },
                { sha256 = '621008afc4f5d59357fcf06ffa644dd5aade5e091bdc363742710445f73cdaf8', allowed = true },
              },
            },
          },
        },
      },
    },
  },

  on_attach = function(client, bufnr)
    options.on_attach(client)

    vim.keymap.set('n', '<leader>df', jdtls.test_class, { buffer = bufnr, desc = '[D]ebug [F]ull' })
    vim.keymap.set('n', '<leader>dn', jdtls.test_nearest_method, { buffer = bufnr, desc = '[D]ebug [N]earest Method' })
  end,
}
