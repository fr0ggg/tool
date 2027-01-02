-- TELEPATIA (stella F, colpo): ti porti due dita alla tempia, "TI LEGGO...". Sopra la testa del nemico
-- spunta una nuvoletta di pensiero viola con un "?" dentro, legata alla tua testa da un filo di luce.
-- La tiri fuori come un palloncino (lui resta confuso: "COSA STAVO FACENDO?"), la fai arrivare sopra di
-- te, la strizzi in una sfera lucente e gliela rispedisci in testa (cerchio viola): "BZZT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(170, 90, 255)
	local LILAC = Color3.fromRGB(215, 180, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or PURPLE)
			local soft = item.colors[2] or LILAC
			S.say(u.model, "TI LEGGO...", c, 0.9)
			S.show("glyphs", u, { tx = "~", c = c, n = 3, mode = "rise", dur = 0.8 })
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local base = e and G.pos(e) or S.aim(u, rec.ps.aim, 40)
				-- la nuvoletta: tre bolle e due palline che scendono verso la testa
				local puffs = {}
				local offs = { Vector3.new(-0.9, 0, 0), Vector3.new(0.9, 0.1, 0), Vector3.new(0, 0.7, 0), Vector3.new(0.3, -1.6, 0), Vector3.new(0.5, -2.4, 0) }
				local sizes = { 2.2, 2.2, 2.4, 0.7, 0.4 }
				for i = 1, 5 do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = soft, transp = 0.15, life = 3 })
				end
				local thread = S.part({ size = Vector3.new(0.12, 0.12, 1), color = c, neon = true, life = 2.2 })
				local st = { pos = base + UP * 6.5, scale = 0, squeeze = 0, thread = true }
				S.say(puffs[3], "?", c, 1.2)
				S.loop(function()
					if not puffs[1].Parent then
						return false
					end
					for i = 1, 5 do
						local sz = sizes[i] * st.scale * (1 - st.squeeze * 0.55)
						puffs[i].Size = Vector3.new(sz, sz, sz)
						puffs[i].CFrame = CFrame.new(st.pos + offs[i] * (1 - st.squeeze))
					end
					if st.thread and thread.Parent and u.root then
						local a = u.root.Position + UP * 2
						local b = st.pos - UP * 1.5
						thread.Size = Vector3.new(0.12, 0.12, (b - a).Magnitude)
						thread.CFrame = CFrame.lookAt((a + b) / 2, b)
					end
					return true
				end, 3)
				S.anim(0.35, function(a)
					st.scale = S.ease.back(a)
				end)
				S.seq({
					-- tirata fuori: il nemico resta confuso
					{ 0.55, function()
						if e and e.alive and S.alive(rec) then
							S.status(e, "confuse", 1.2, 1, u)
							S.show("label", G.pos(e) + UP * 4, { tx = "COSA STAVO FACENDO?", c = soft, size = 0.8 })
						end
						local p0 = st.pos
						S.anim(0.55, function(a)
							if u.root then
								st.pos = p0:Lerp(u.root.Position + UP * 6, S.ease.inOut(a))
							end
						end)
					end },
					-- strizzata: diventa una sfera lucente
					{ 1.1, function()
						st.thread = false
						S.remove(thread)
						S.say(u.model, "STRIZZ!", c, 0.5)
						S.anim(0.3, function(a)
							st.squeeze = a
						end, function()
							for i = 1, 5 do
								puffs[i].Material = Enum.Material.Neon
								puffs[i].Color = c
							end
						end)
					end },
					-- e torna in testa al nemico
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local at = S.ground(e and e.alive and G.pos(e) or base)
						S.warn(at, 3.5, 0.95, c)
						G.after(0.45, function()
							S.say(u.model, "PENSA A QUESTO!", c, 0.7)
							local p0 = st.pos
							S.anim(0.5, function(a)
								st.pos = p0:Lerp(at + UP * 3, a) + UP * (3 * 4 * a * (1 - a))
							end, function()
								for i = 1, 5 do
									S.remove(puffs[i])
								end
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.flash(at + UP * 3, c, 4)
								S.show("label", at + UP * 5, { tx = "BZZT!", c = c, size = 1.2 })
								local _, list = S.hit(u, at, 3.5, 11 * k, { knock = 15, stun = 0.8, fx = item.fx, bag = rec })
								for i = 1, math.min(#list, 3) do
									S.show("glyphs", list[i].u, { tx = "?!", c = c, n = 4, mode = "orbit", dur = 1.2 })
								end
							end)
						end, "telepatia ritorno")
					end },
				})
			end, "telepatia")
		end,
	}
end
