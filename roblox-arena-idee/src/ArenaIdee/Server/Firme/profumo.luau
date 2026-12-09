-- PROFUMO (stella J, aura): la nuvola che fa innamorare resta. In piu' sopra il nemico compare una boccetta
-- di cristallo con la pompetta: "EAU DE ARENA!". Ogni spruzzo libera una NOTA del profumo, un anello che si
-- allarga attorno a lui: la NOTA DI TESTA (agrumi gialli, lo incanta), la NOTA DI CUORE (rosa, fiori e
-- cuoricini) e infine la NOTA DI FONDO (viola scuro, intensissima) che lo stende: "CHE FRAGRANZA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(255, 200, 230)
	local GOLD = Color3.fromRGB(240, 200, 80)
	local NOTES = {
		{ "NOTA DI TESTA!", Color3.fromRGB(240, 230, 90), 2, 3.5 },
		{ "NOTA DI CUORE!", Color3.fromRGB(255, 110, 170), 4, 4.5 },
		{ "NOTA DI FONDO!", Color3.fromRGB(130, 60, 190), 7, 5.5 },
	}

	local function spray(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(e))
		local T = P + UP * 9
		local bottle = S.prop("bottle", "potion", { item.colors[1] or GLASS, item.colors[3] or GOLD, item.colors[2] or GLASS }, 3 * sz)
		S.remove(bottle, 3.3)
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = item.colors[1] or GLASS, life = 3.3 })
		local st = { squeeze = 0 }
		S.loop(function(dt, t)
			if not (bottle.Parent and bulb.Parent) then
				return false
			end
			S.place(bottle, CFrame.new(T + UP * math.sin(t * 3) * 0.3) * CFrame.Angles(0, t * 1.5, 0))
			local s = 1.3 * (1 - st.squeeze * 0.45)
			bulb.Size = Vector3.new(s, s, s)
			bulb.CFrame = CFrame.new(T + UP * (3.3 * sz) + Vector3.new(1.2, 0, 0))
			return t < 3.3
		end, 3.3)
		S.say(T + UP * 5, "EAU DE ARENA!", GOLD, 1)
		local function note(i, at)
			local nt = NOTES[i]
			local col, r = nt[2], nt[4] * sz
			S.seq({
				{ at - 0.65, function()
					S.warn(P, r, 0.65, col)
					S.anim(0.2, function(a)
						st.squeeze = math.sin(a * math.pi)
					end)
					S.fx("cone", { c = col, dir = Vector3.new(0, -1, 0.01), from = T, range = 7 })
				end },
				{ at, function()
					if not u.alive then
						return
					end
					local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = col, neon = true, transp = 0.4, life = 0.7 })
					S.anim(0.5, function(a)
						if ring.Parent then
							local dd = 2 + a * r * 2
							ring.Size = Vector3.new(0.2, dd, dd)
							ring.CFrame = CFrame.new(P + UP * (0.3 + a * 2)) * CFrame.Angles(0, 0, math.pi / 2)
							ring.Transparency = 0.4 + a * 0.6
						end
					end)
					S.show("label", P + UP * (5 + i), { tx = nt[1], c = col, size = 0.9 + i * 0.12 })
					local opts = { knock = (i == 3) and 30 or 0, fx = item.fx, bag = bag }
					if i == 3 then
						opts.up = 12
						opts.stun = 0.6
					end
					local _, list = S.hit(u, P, r, nt[3] * k, opts)
					if i == 1 then
						for j = 1, #list do
							S.status(list[j].u, "charm", 1.2, 1, u)
						end
						S.show("sparkle", P + UP * 3, { c = col, n = 10 })
					elseif i == 2 then
						S.show("glyphs", P + UP * 3, { tx = "<3", c = col, n = 8, mode = "rise" })
					else
						S.show("smoke", P + UP * 2, { c = col, n = 10 })
						S.say(P + UP * 9, "CHE FRAGRANZA!", col, 0.9)
					end
				end },
			})
		end
		note(1, 0.9)
		note(2, 1.6)
		note(3, 2.4)
		G.after(2.8, function()
			if bottle.Parent then
				S.fade(bottle, 0.4)
			end
			if bulb.Parent then
				S.fade(bulb, 0.4)
			end
		end, "profumo fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			spray(ps, item)
		end,
	}
end
