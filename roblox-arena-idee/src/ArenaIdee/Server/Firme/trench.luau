-- TRENCH (stella Q, buff): bavero alzato e sparisci veloce, come sempre. In piu' attorno al nemico spuntano
-- quattro TRENCH vuoti col cappello calato che gli girano intorno in un girotondo misterioso: "QUALE SARA'?".
-- Girano sempre piu' in fretta, poi si fermano e uno alla volta alzano il cappello: "NO.", "NEMMENO.",
-- "NON IO." e si afflosciano a terra. Il quarto alza il bavero: "ERO IO!" e gli da' una spallata (il cerchio avvisa).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEIGE = Color3.fromRGB(196, 170, 120)
	local BROWN = Color3.fromRGB(95, 70, 45)
	local SAY = { "NO.", "NEMMENO.", "NON IO." }

	local function go(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.3)
		local c1 = item.colors[1] or BEIGE
		local c2 = item.colors[2] or BROWN
		local c = G.fxColor(item.fx, c2)
		local L = 3.3
		local coats = {}
		for i = 1, 4 do
			local co = { ang = (i - 1) * math.pi / 2, fall = 0, hat = 0 }
			co.body = S.part({ size = Vector3.new(2.2, 3.8, 1.3) * sz, color = c1, mat = "Fabric", life = L })
			co.collar = S.part({ size = Vector3.new(2.4, 0.9, 1.5) * sz, color = c1, mat = "Fabric", life = L })
			co.brim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6) * sz, color = c2, life = L })
			co.crown = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 1.6, 1.6) * sz, color = c2, life = L })
			coats[i] = co
		end
		local st = { cx = S.ground(G.pos(e)), r = 6.5, speed = 1, lunge = 0, from = nil, to = nil }
		local lead = coats[4]
		S.loop(function(dt)
			if not lead.body.Parent then
				return false
			end
			if st.speed > 0 and e.alive then
				st.cx = st.cx:Lerp(S.ground(G.pos(e)), math.min(1, dt * 4))
			end
			for i = 1, 4 do
				local co = coats[i]
				co.ang = co.ang + dt * st.speed
				local p = st.cx + Vector3.new(math.cos(co.ang), 0, math.sin(co.ang)) * st.r
				if co == lead and st.from then
					p = st.from:Lerp(st.to, st.lunge)
				end
				local look = CFrame.lookAt(p, Vector3.new(st.cx.X, p.Y, st.cx.Z))
				local cf = look * CFrame.new(0, 0.3, 0) * CFrame.Angles(-co.fall * 1.45, 0, 0) * CFrame.new(0, 1.9 * sz, 0)
				co.body.CFrame = cf
				co.collar.CFrame = cf * CFrame.new(0, 1.9 * sz, 0) * CFrame.Angles(-0.25, 0, 0)
				local h = cf * CFrame.new(0, (2.6 + co.hat * 3) * sz, 0)
				co.brim.CFrame = h * CFrame.Angles(0, 0, math.pi / 2)
				co.crown.CFrame = h * CFrame.new(0, 0.5 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.say(st.cx + UP * 7, "QUALE SARA'?", c1, 1.2)
		S.status(e, "slow", 1.4)
		S.anim(1.3, function(a)
			st.speed = 1.5 + 7 * math.sin(a * math.pi) + (1 - a) * 2
		end, function()
			st.speed = 0
		end)
		for i = 1, 3 do
			G.after(1.35 + (i - 1) * 0.3, function()
				local co = coats[i]
				if not co.body.Parent then
					return
				end
				S.say(co.crown, SAY[i], c2, 0.6)
				S.anim(0.25, function(a)
					co.hat = a
				end, function()
					S.anim(0.25, function(a)
						co.fall = a
					end)
				end)
			end, "trench cappello")
		end
		G.after(2.05, function()
			if not (u.alive and lead.body.Parent) then
				return
			end
			local P = st.cx
			if e.alive then
				P = S.ground(G.pos(e))
			end
			S.warn(P, 3.5, 0.65, c)
			S.say(lead.crown, "ERO IO!", c1, 0.8)
			st.from = lead.body.Position - UP * (lead.body.Position.Y - P.Y)
			st.to = P
			G.after(0.35, function()
				S.anim(0.3, function(a)
					st.lunge = S.ease.inOut(a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SPALLATA!", c = c1, size = 1.2 })
					S.fx("pop", { c = c1, pos = P + UP * 2, r = 3 })
					S.hit(u, P, 3.5, 10 * k, { knock = 38, up = 8, stun = 0.5, fx = item.fx, bag = bag })
				end)
			end, "trench spallata")
		end, "trench io")
		G.after(2.9, function()
			for i = 1, 4 do
				for _, p in ipairs({ coats[i].body, coats[i].collar, coats[i].brim, coats[i].crown }) do
					if p.Parent then
						S.fade(p, 0.35)
					end
				end
			end
		end, "trench via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "trench")
		end,
	}
end
