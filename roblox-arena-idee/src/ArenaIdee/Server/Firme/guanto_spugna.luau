-- GUANTO DI SPUGNA (stella S, melee): le strofinate esfolianti che ti rinfrescano restano. Al primo colpo e poi
-- ogni quattro il guanto ti si sfila dalla mano, vola dietro al nemico e gli fa il GRATTINO sulla schiena, a
-- cerchietti, "GRAT GRAT!" (il cerchio avvisa). Lui si scioglie dalla contentezza, "AAAH... PROPRIO LI'!", e
-- resta incantato tra i cuoricini. Ma il guanto prende la rincorsa, "E ORA... ", e gli molla una bella
-- PACCA amichevole sulla schiena: "PACCA!", che lo spedisce lontano tutto lucido e profumato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 200, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function scratch(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cP)
		local L = 3.1
		local mitt = S.part({ shape = "Ball", size = Vector3.new(1.4, 2.8, 2.2), color = cP, mat = "Fabric", life = L })
		local thumb = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.3, 0.9), color = cP, mat = "Fabric", life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2, 2), color = cW, mat = "Fabric", life = L })
		-- pos = centro del guanto, mode = "free" (segue st.pos) o "back" (sulla schiena del nemico), rub = cerchietti, pull = rincorsa
		local st = { pos = G.pos(u) + UP * 2, mode = "free", rub = 0, pull = 0 }
		local face = Vector3.new(0, 0, -1)
		S.loop(function(dt, t)
			if not mitt.Parent then
				return false
			end
			if st.mode == "back" and e.alive then
				local ep = G.pos(e)
				local d = G.flatDir(G.pos(u), ep)
				if d.Magnitude > 0.1 then
					face = d
				end
				local side = Vector3.new(-face.Z, 0, face.X)
				st.pos = ep + face * (1.5 + st.pull) + UP * (0.8 + st.pull * 0.3) + (side * math.cos(t * 16) + UP * math.sin(t * 16)) * 0.45 * st.rub
			end
			local cf = CFrame.lookAt(st.pos, st.pos - face)
			mitt.CFrame = cf
			thumb.CFrame = cf * CFrame.new(1, -0.3, 0) * CFrame.Angles(0, 0, -0.5)
			cuff.CFrame = cf * CFrame.new(0, -1.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.say(u.model, "UN GRATTINO?", cP, 0.6)
		local from = st.pos
		S.anim(0.4, function(a)
			if e.alive then
				local ep = G.pos(e)
				st.pos = from:Lerp(ep + G.flatDir(G.pos(u), ep) * 1.5 + UP * 0.8, a) + UP * (4 * a * (1 - a) * 3)
			end
		end, function()
			st.mode = "back"
			st.rub = 1
		end)
		local P
		G.after(0.4, function()
			if u.alive and e.alive then
				P = S.ground(G.pos(e))
				S.warn(P, 3.5, 0.6, c)
				S.show("label", P + UP * 6, { tx = "GRAT GRAT!", c = cW, size = 0.8 })
			end
		end, "guanto avviso")
		G.after(1.0, function()
			if not (u.alive and P) then
				return
			end
			local n, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "charm", 1.1, 1, u)
			end
			if n > 0 then
				S.say(P + UP * 5, "AAAH... PROPRIO LI'!", cP, 0.8)
				S.show("glyphs", e, { tx = "<3", c = Color3.fromRGB(255, 110, 150), n = 5, mode = "rise" })
			end
		end, "guanto grattino")
		local lock
		G.after(1.45, function()
			if not (u.alive and e.alive) then
				return
			end
			st.rub = 0
			lock = S.ground(G.pos(e))
			S.warn(lock, 4, 0.6, c)
			S.say(lock + UP * 7, "E ORA...", cW, 0.5)
			S.anim(0.45, function(a)
				st.pull = 3 * S.ease.out(a)
			end)
		end, "guanto rincorsa")
		G.after(2.05, function()
			if not (u.alive and lock) then
				return
			end
			S.anim(0.1, function(a)
				st.pull = 3 - 3.6 * a
			end)
			S.show("label", lock + UP * 7, { tx = "PACCA!", c = c, size = 1.4 })
			S.show("sparkle", lock + UP * 3, { c = cW, n = 10 })
			S.fx("pulse", { c = cP, pos = lock + UP * 2, r = 4 })
			S.hit(u, lock + face * 2.5, 5, 9 * k, { knock = 42, up = 10, fx = item.fx, bag = bag })
		end, "guanto pacca")
		G.after(2.45, function()
			st.mode = "free"
			local a0 = st.pos
			S.anim(0.4, function(a)
				if u.alive then
					st.pos = a0:Lerp(G.pos(u) + UP * 2, a)
				end
			end, function()
				S.fade(mitt, 0.2)
				S.fade(thumb, 0.2)
				S.fade(cuff, 0.2)
			end)
		end, "guanto torna")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.1, function()
				scratch(ps, item)
			end, "guanto_spugna")
		end,
	}
end
