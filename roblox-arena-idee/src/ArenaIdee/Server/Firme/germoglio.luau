-- GERMOGLIO (stella N, transform): diventi un germoglietto piccolo e difficile da colpire, come sempre.
-- In piu' ai lati del nemico spuntano le tue due PRIME FOGLIOLINE, enormi, che lo salutano "CIAO!" (cerchio
-- verde)... e poi battono le mani con lui in mezzo: "CLAP!", resta un attimo intontito. Sotto i suoi piedi
-- il fusticino sbadiglia "UAAAH..." e fa la STIRACCHIATA: si allunga di colpo e lo spara in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(130, 215, 90)
	local SOIL = Color3.fromRGB(105, 75, 45)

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
		local cL = item.colors[1] or LEAF
		local cS = item.colors[2] or SOIL
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local leaves, veins = {}, {}
		for i = 1, 2 do
			leaves[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.1, 3.6), color = cL, mat = "Grass", life = L })
			veins[i] = S.part({ size = Vector3.new(0.5, 0.1, 0.25), color = cL:Lerp(Color3.new(1, 1, 1), 0.4), life = L })
		end
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = cL:Lerp(Color3.new(0, 0, 0), 0.15), mat = "Grass", life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.6, 1.2), color = cL, mat = "Grass", life = L })
		local dirt = S.part({ shape = "Ball", size = Vector3.new(3, 0.6, 3), color = cS, mat = "Ground", life = L })
		dirt.CFrame = CFrame.new(P)
		local st = { grow = 0, ang = -0.6, wave = 0, h = 0 }
		S.loop(function(dt, t)
			if not stem.Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local pivot = P + side * s * 3.3
				local th = st.ang + math.sin(t * 8) * 0.25 * st.wave
				local len = 6.5 * st.grow
				leaves[i].Size = Vector3.new(0.4, math.max(0.1, len), 3.6 * math.max(0.2, st.grow))
				local cf = CFrame.lookAt(pivot, pivot + d) * CFrame.Angles(0, 0, s * th)
				leaves[i].CFrame = cf * CFrame.new(0, len / 2, 0)
				veins[i].Size = Vector3.new(0.5, math.max(0.1, len * 0.8), 0.25)
				veins[i].CFrame = cf * CFrame.new(-s * 0.1, len / 2, 0)
			end
			stem.Size = Vector3.new(math.max(0.1, st.h), 1, 1)
			stem.CFrame = CFrame.new(P + UP * (st.h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			tip.CFrame = CFrame.new(P + UP * (st.h + 0.3)) * CFrame.Angles(0, t * 2, 0)
			return u.alive
		end, L)
		S.say(G.pos(u) + UP * 4, "PIANTINA IN AZIONE!", cL, 0.8)
		S.warn(P, 3.6, 0.9, c)
		S.anim(0.4, function(a)
			st.grow = S.ease.back(a)
		end, function()
			st.wave = 1
			S.show("label", P + UP * 7, { tx = "CIAO!", c = cL, size = 0.9 })
		end)
		G.after(0.9, function()
			if not u.alive then
				return
			end
			st.wave = 0
			S.anim(0.12, function(a)
				st.ang = -0.6 + 1.2 * a
			end)
			S.show("label", P + UP * 8, { tx = "CLAP!", c = c, size = 1.3 })
			S.show("ring", P + UP * 3, { c = cL, r = 3.5, dur = 0.3 })
			S.hit(u, P, 3.6, 6 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = bag })
		end, "germoglio clap")
		G.after(1.15, function()
			if not u.alive then
				return
			end
			S.anim(0.3, function(a)
				st.ang = 0.6 - 1.1 * a
			end)
			S.say(tip, "UAAAH...", cL, 0.8)
			S.warn(P, 3.2, 0.85, c)
			S.anim(0.8, function(a)
				st.h = 0.6 + 0.6 * a
			end)
		end, "germoglio sbadiglio")
		G.after(2.0, function()
			if not u.alive then
				return
			end
			S.anim(0.22, function(a)
				st.h = 1.2 + 7 * S.ease.back(a)
			end)
			S.show("label", P + UP * 9, { tx = "STIRACCHIATA!", c = c, size = 1.2 })
			S.fx("uproot", { pos = P, r = 3 })
			S.hit(u, P, 3.2, 8 * k, { knock = 6, up = 42, fx = item.fx, bag = bag })
		end, "germoglio stiracchiata")
		G.after(2.6, function()
			for i = 1, 2 do
				S.fade(leaves[i], 0.4)
				S.fade(veins[i], 0.4)
			end
			S.fade(stem, 0.4)
			S.fade(tip, 0.4)
			S.fade(dirt, 0.4)
		end, "germoglio fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				act(ps, item)
			end, "germoglio")
		end,
	}
end
