-- PIANGERE (stella D, arma): gli spruzzi normali restano. Ogni tanto scoppi in un pianto a dirotto
-- "BUAAAH!": dagli occhi partono due getti di lacrime ad arco, come due idranti, e dove cadono si
-- allarga una pozza azzurra (cerchio d'avviso). Chi ci sta dentro si bagna e rallenta; alla fine
-- scivola di sedere "SCIUFF!" e si commuove anche lui: "SNIF!", con le goccioline che gli piovono
-- dagli occhi, e per un attimo non sa piu' dove andare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEAR = Color3.fromRGB(120, 200, 255)
	local POOL = Color3.fromRGB(80, 160, 230)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function sob(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		w.sobAt = G.now()
		local k = S.mul(item)
		local c = G.fxColor(item.fx, TEAR)
		local e = S.enemy(u, 30)
		local center = e and S.ground(G.pos(e)) or S.front(u, 12)
		local R = 5.5 * math.clamp(item.size or 1, 0.8, 1.5)
		S.say(u.model, "BUAAAH!", c, 1.2)
		S.warn(center, R, 0.7, c)
		-- due getti di lacrime: gocce che corrono lungo due archi
		local drops = {}
		for i = 1, 10 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = TEAR, mat = "Glass", transp = 0.2, life = 1.9 })
		end
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = POOL, mat = "Glass", transp = 0.3, life = 3 })
		S.anim(1.8, function(a)
			if not (u.alive and u.root) then
				return
			end
			local side = u.root.CFrame.RightVector
			for i = 1, 10 do
				local eye = (i % 2 == 0) and 1 or -1
				local from = u.root.Position + UP * 1.6 + side * (0.35 * eye)
				local to = center + side * (R * 0.4 * eye)
				local f = (a * 3 + i / 10) % 1
				drops[i].CFrame = CFrame.new(from:Lerp(to, f) + UP * (6 * f * (1 - f)))
			end
			local r = R * 2 * math.min(1, a * 1.6)
			pool.Size = Vector3.new(0.15, r, r)
			pool.CFrame = CFrame.new(center + UP * 0.08) * FLAT
		end, function()
			for i = 1, 10 do
				S.remove(drops[i])
			end
			S.fade(pool, 1)
		end)
		local steps = {}
		for j = 1, 3 do
			steps[j] = { 0.3 + j * 0.4, function()
				if u.alive then
					S.hit(u, center, R, 3 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = w })
				end
			end }
		end
		steps[4] = { 1.7, function()
			if not u.alive then
				return
			end
			S.show("label", center + UP * 4, { tx = "SCIUFF!", c = c })
			local _, hits = S.hit(u, center, R, 5 * k, { knock = 35, bag = w })
			for i = 1, math.min(3, #(hits or {})) do
				local t = hits[i].u
				S.status(t, "confuse", 1.3)
				if t.model then
					S.say(t.model, "SNIF!", TEAR, 1.2)
				end
				S.show("glyphs", t, { tx = "''''", c = TEAR, mode = "rain", n = 6, dur = 1.2 })
			end
		end }
		S.seq(steps)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.sobAt and G.now() - w.sobAt < 4) then
				return false
			end
			return sob(ps, item, w)
		end,
	}
end
