-- ALIENO MUTAFORMA (stella L, transform): diventi una pozza aliena che scivola sotto i colpi, come sempre.
-- In piu' una goccia della tua poltiglia argentata scivola fino al nemico e fa il suo numero di
-- TRASFORMISMO: "FORMA... MARTELLO!", si allunga in un martellone di gelatina che si alza e gli cade in
-- testa (prima il cerchio). Torna pozza, gorgoglia, e "FORMA... MOLLA!": diventa una molla gigante sotto i
-- suoi piedi, si schiaccia (nuovo cerchio) e "BOING!" lo spara in alto. Poi s'inchina e si scioglie: "TA-DAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local GOO = Color3.fromRGB(120, 255, 140)

	local function act(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local cG = item.colors[2] or GOO
		local c = G.fxColor(item.fx, cG)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local blob = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.2, 2.4), color = cS, mat = "Foil", life = L })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.9, 0.9), color = cS, mat = "Foil", transp = 1, life = L })
		local head = S.part({ size = Vector3.new(3.6, 2.4, 2.4), color = cG, mat = "Glass", transp = 1, life = L })
		local rings = {}
		for i = 1, 5 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.6, 3.6), color = (i % 2 == 0) and cG or cS, mat = "Foil", transp = 1, life = L })
		end
		local st = { mode = "blob", pos = S.ground(G.pos(u) + d * 2), tilt = 0, squash = 1, hit = P }
		S.loop(function(dt, t)
			if not blob.Parent then
				return false
			end
			local wob = 1 + math.sin(t * 10) * 0.08
			if st.mode == "blob" then
				blob.Transparency = 0
				blob.Size = Vector3.new(2.4 * wob, 1.2 / wob, 2.4 * wob)
				blob.CFrame = CFrame.new(st.pos + UP * 0.5)
			else
				blob.Transparency = 1
			end
			local showH = st.mode == "hammer"
			handle.Transparency = showH and 0 or 1
			head.Transparency = showH and 0.1 or 1
			if showH then
				local base = st.hit - d * 4 + UP * 1.2
				local pivot = CFrame.lookAt(base, base + d) * CFrame.Angles(st.tilt, 0, 0)
				handle.CFrame = pivot * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				head.CFrame = pivot * CFrame.new(0, 4.4, 0)
			end
			local showS = st.mode == "spring"
			for i = 1, #rings do
				rings[i].Transparency = showS and 0 or 1
				if showS then
					rings[i].CFrame = CFrame.new(st.hit + UP * (0.3 + (i - 1) * 0.8 * st.squash)) * CFrame.Angles(0, t * 4 + i, math.pi / 2)
				end
			end
			return u.alive
		end, L)
		-- scivola fino al nemico
		local from = st.pos
		S.anim(0.35, function(a)
			st.pos = from:Lerp(P - d * 3, a)
		end)
		S.say(blob, "BLOB BLOB", c, 0.5)
		G.after(0.4, function()
			if not u.alive then
				return
			end
			st.hit = S.ground(e.alive and G.pos(e) or P)
			st.mode = "hammer"
			st.tilt = math.rad(20)
			S.say(head, "FORMA... MARTELLO!", c, 0.8)
			S.warn(st.hit, 3.4, 0.75, c)
			S.anim(0.6, function(a)
				st.tilt = math.rad(20 + 40 * a)
			end)
		end, "mutaforma martello")
		G.after(1.15, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				st.tilt = math.rad(60 - 150 * a * a)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", st.hit + UP * 6, { tx = "SPLAT!", c = c, size = 1.2 })
				S.fx("thud", { pos = st.hit, r = 3 })
				S.hit(u, st.hit, 3.4, 7 * k, { knock = 6, stun = 0.5, slow = 1.5, fx = item.fx, bag = bag })
			end)
		end, "mutaforma splat")
		G.after(1.6, function()
			if not u.alive then
				return
			end
			st.mode = "blob"
			st.pos = st.hit - d * 2
			S.say(blob, "GLU GLU...", cS, 0.5)
		end, "mutaforma pozza")
		G.after(1.95, function()
			if not u.alive then
				return
			end
			st.hit = S.ground(e.alive and G.pos(e) or st.hit)
			st.mode = "spring"
			st.squash = 1
			S.say(rings[5], "FORMA... MOLLA!", c, 0.8)
			S.warn(st.hit, 3.4, 0.7, c)
			S.anim(0.6, function(a)
				st.squash = 1 - 0.75 * a
			end)
		end, "mutaforma molla")
		G.after(2.7, function()
			if not u.alive then
				return
			end
			S.anim(0.15, function(a)
				st.squash = 0.25 + 1.75 * S.ease.out(a)
			end)
			S.show("label", st.hit + UP * 7, { tx = "BOING!", c = c, size = 1.4 })
			S.show("ring", st.hit, { c = cG, r = 5, n = 2 })
			S.hit(u, st.hit, 3.4, 8 * k, { knock = 4, up = 45, fx = item.fx, bag = bag })
		end, "mutaforma boing")
		G.after(3.1, function()
			st.mode = "blob"
			S.say(blob, "TA-DAA!", c, 0.6)
			S.fade(blob, 0.45)
		end, "mutaforma fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				act(ps, item)
			end, "alieno_mutaforma")
		end,
	}
end
