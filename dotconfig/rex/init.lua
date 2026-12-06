rex.bind("cmd+alt+shift+p", "client.palette.toggle")

rex.bind("cmd+0", "client.font.reset")
rex.bind("cmd+shift+=", "client.font.increase")
rex.bind("cmd+-", "client.font.decrease")

-- ctrl+t sent literally so shpool's detach chord is the same with and without KKP.
rex.bind("ctrl+t", "pane.send_key", { key = "ctrl+t" })
