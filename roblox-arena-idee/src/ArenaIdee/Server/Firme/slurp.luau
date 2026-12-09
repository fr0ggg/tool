-- SLURP (stella P, force): il risucchio rumorosissimo che tira tutti verso la ciotola resta. Al primo uso e
-- poi ogni terzo, davanti a te compare una ciotola fumante e UN SOLO spaghettone lunghissimo parte fino al
-- nemico (la striscia accesa avvisa) e gli si attorciglia attorno: "PRESO!". Poi parte il risucchio: le
-- lettere giganti S... L... U... R... P... escono una alla volta lungo lo spaghetto mentre il nemico viene
-- tirato verso la ciotola. In fondo la coda dello spaghetto fa la frustata e schizza brodo: "CIAK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOWL = Color3.fromRGB(200, 60, 50)
	local NOODLE = Color3.fromRGB(245, 220, 140)
	local BROTH = Color3.fromRGB(205, 150, 80)
	local WORD = { "S", "L", "U", "R", "P!" }

	local function slurp(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not e then
			return
		end
		w.slurpT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[2] or BOWL
		local cN = item.colors[1] or NOODLE
		local c = G.fxColor(item.fx, cN)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local B = S.ground(G.pos(u) + d * 4)
		local L = 2.9
		local bowl = S.part({ shape = "Ball", size = Vector3.new(4, 2.6, 4), color = cB, life = L })
		local soup = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.4, 3.4), color = BROTH, life = L })
		local noodle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.6, 0.6), color = cN, life = L })
		local coil = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3.6, 3.6), color = cN, transp = 1, life = L })
		local st = { reach = 0, coil = 0, on = true }
		local mouth = B + UP * 1.6
		S.loop(function(dt, t)
			if not (st.on and bowl.Parent) then
				return false
			end
			bowl.CFrame = CFrame.new(B + UP * 0.6)
			soup.CFrame = CFrame.new(mouth) * CFrame.Angles(0, 0, math.pi / 2)
			local tip = e.alive and (G.pos(e) + UP * 0.5) or (mouth + d * 10)
			local to = mouth:Lerp(tip, st.reach)
			local len = math.max(0.1, (to - mouth).Magnitude)
			local wig = math.sin(t * 18) * 0.15
			noodle.Size = Vector3.new(len, 0.6, 0.6)
			noodle.CFrame = CFrame.lookAt((mouth + to) / 2, to) * CFrame.Angles(wig, math.pi / 2, 0)
			if st.coil > 0 then
				coil.Transparency = 0.1
				coil.CFrame = CFrame.new(tip) * CFrame.Angles(0, t * 8, math.pi / 2)
			end
			return u.alive
		end, L)
		S.show("smoke", mouth + UP, { c = Color3.fromRGB(240, 240, 240), n = 4, r = 1 })
		local lane = S.part({ size = Vector3.new(1.4, 0.15, 30), color = c, neon = true, transp = 0.45, life = 0.6 })
		lane.CFrame = CFrame.lookAt(B + d * 15 + UP * 0.1, B + d * 16 + UP * 0.1)
		S.say(mouth + UP * 3, "UNO SPAGHETTO SOLO!", cN, 0.6)
		S.seq({
			{ 0.4, function()
				S.anim(0.2, function(a)
					st.reach = a
				end)
			end },
			{ 0.6, function()
				if not (u.alive and e.alive) then
					return
				end
				if G.hitDist(e, mouth, mouth + d * 30) > 2.5 + (e.radius or 1) then
					st.reach = 0.6
					return
				end
				st.coil = 1
				S.show("label", G.pos(e) + UP * 5, { tx = "PRESO!", c = cN, size = 1 })
				S.hitOne(u, e, 3 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = bag })
			end },
		})
		for i = 1, 5 do
			G.after(0.8 + i * 0.22, function()
				if not (u.alive and st.coil > 0 and e.alive) then
					return
				end
				local q = mouth:Lerp(G.pos(e), 0.2 + i * 0.13) + UP * (3 + i * 0.3)
				S.show("label", q, { tx = WORD[i], c = cN, size = 0.8 + i * 0.15 })
				local pull = G.flatDir(G.pos(e), B)
				G.knock(e, pull * 14 + UP * 3)
				if i == 5 then
					st.at = S.ground(G.pos(e))
					S.warn(st.at, 4, 0.65, BROTH)
				end
			end, "slurp lettera")
		end
		S.seq({
			{ 2.55, function()
				if not u.alive then
					return
				end
				st.coil = 0
				coil.Transparency = 1
				S.anim(0.15, function(a)
					st.reach = 1 - a
				end)
				local at = st.at
				if not at then
					return
				end
				S.show("label", at + UP * 6, { tx = "CIAK!", c = BROTH, size = 1.4 })
				S.show("props", at + UP * 2, { mode = "ball", c = BROTH, c2 = cN, n = 10, size = 0.5 })
				S.hit(u, at, 4, 8 * k, { knock = 16, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				S.fade(bowl, 0.15)
				S.fade(soup, 0.15)
				S.fade(noodle, 0.15)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.slurpT or 0) then
				return
			end
			slurp(ps, item, w)
		end,
	}
end
