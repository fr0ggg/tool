-- SUBWOOFER (stella R, aura): i bassi che scaraventano via tutti restano. In piu' accanto a te si piazza il
-- subwoofer e pompa "BUM... BUM..." cosi' forte che sopra il nemico compare il SOFFITTO del vicino di sopra.
-- Dal soffitto spunta il manico della scopa che batte "TOC! TOC!" proprio in testa al nemico (il cerchio e'
-- l'avviso), con il fumetto "ABBASSA IL VOLUME!". Il subwoofer: "COSA? NON SENTO!"... e alza i bassi al
-- massimo: "BUUUUM!", l'onda spazza via il nemico e fa tremare il soffitto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local PURPLE = Color3.fromRGB(170, 70, 255)
	local CEIL = Color3.fromRGB(225, 220, 210)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local STRAW = Color3.fromRGB(230, 200, 100)

	local function party(ps, item)
		local u = ps.unit
		print("DBGSUB", u and u.alive, u and S.enemy(u, 50) ~= nil)
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or BLACK
		local cP = item.colors[2] or PURPLE
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = A + side * 4 + d * 1.5
		local L = 3.5
		local box = S.part({ size = Vector3.new(4, 4.4, 3.4), color = cK, cf = S.face(B + UP * 2.2, d), life = L })
		local cone = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.4, 3.4), color = cP, neon = true, life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cK, life = L })
		local ceil = S.part({ size = Vector3.new(9, 0.8, 9), color = CEIL, transp = 1, life = L })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.4, 0.4), color = WOOD, mat = "Wood", transp = 1, life = L })
		local brush = S.part({ size = Vector3.new(2.4, 1.2, 0.6), color = STRAW, mat = "Fabric", transp = 1, life = L })
		-- pump: cono in fuori; poke: quanto scende la scopa; cy: altezza del soffitto; wob: soffitto che trema
		local st = { pump = 0, poke = 0, cy = 13, wob = 0 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local F = S.face(B + UP * 2.2, d) * CFrame.new(0, 0, -1.7 - 0.6 * st.pump)
			cone.CFrame = F * CFrame.Angles(0, math.pi / 2, 0)
			cap.CFrame = F * CFrame.new(0, 0, -0.3)
			local top = P + UP * st.cy + Vector3.new(math.sin(t * 40) * 0.3 * st.wob, 0, 0)
			ceil.CFrame = CFrame.new(top)
			local tip = top - UP * (0.4 + 7.5 * st.poke)
			stick.CFrame = CFrame.new(tip + UP * 3.5) * CFrame.Angles(0, 0, math.pi / 2)
			brush.CFrame = CFrame.new(tip + UP * 7.4)
			return u.alive
		end, L)
		local function beat(big)
			S.anim(big and 0.4 or 0.25, function(a)
				st.pump = math.sin(a * math.pi) * (big and 2 or 1)
			end)
			S.show("ring", B + UP * 2.2 + d * 2, { c = cP, r = big and 7 or 3 })
		end
		S.say(box, "BUM... BUM...", cP, 0.9)
		for j = 0, 3 do
			G.after(j * 0.4, function()
				if box.Parent then
					beat(false)
				end
			end, "subwoofer bum")
		end
		S.seq({
			{ 0.3, function()
				ceil.Transparency = 0.1
				stick.Transparency = 0
				brush.Transparency = 0
				S.say(P + UP * 15, "MA CHE SUCCEDE?!", BLACK, 0.6)
				S.warn(P, 3.5, 1.05, c)
			end },
		})
		local tocs = { 0.85, 1.25 }
		for i = 1, 2 do
			G.after(tocs[i], function()
				if not u.alive then
					return
				end
				S.anim(0.18, function(a)
					st.poke = math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 5, { tx = "TOC!", c = WOOD, size = 1 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = bag })
				if i == 1 then
					S.say(P + UP * 15, "ABBASSA IL VOLUME!", BLACK, 1)
				end
			end, "subwoofer toc")
		end
		S.seq({
			{ 1.45, function()
				S.say(box, "COSA? NON SENTO!", cP, 0.8)
				S.show("meter", B + UP * 6, { tx = "BASSI", c = cP, dur = 0.8 })
				S.warn(P, 5, 0.65, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				beat(true)
				st.wob = 1
				S.show("label", P + UP * 6, { tx = "BUUUUM!", c = cP, size = 1.5 })
				S.fx("pulse", { c = c, pos = P + UP, r = 6 })
				S.shake(P, 0.8)
				S.hit(u, P, 5, 9 * k, { knock = 26, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				st.wob = 0
				for _, p in ipairs({ box, cone, cap, ceil, stick, brush }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				party(ps, item)
			end, "subwoofer")
		end,
	}
end
