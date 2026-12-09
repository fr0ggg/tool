-- MARTELLO CHE SQUITTISCE (stella M, melee): le martellate che squittiscono e stordiscono restano. Al primo
-- colpo e poi ogni quarto la testa di gommapiuma si STACCA dal manico ("OPS!") e rimbalza da sola fino al
-- nemico: a ogni rimbalzo si spiaccica come una gelatina e fa "SQUIT!" (il cerchio avvisa dove ricade).
-- Il terzo rimbalzo va altissimo e ricade di piatto: "SQUIIIIIT!". Poi torna di volo sul manico: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 50, 50)
	local YEL = Color3.fromRGB(255, 215, 50)

	local function bounce(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 32)
		if not e then
			return
		end
		w.squitT = G.now() + 3.6
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cY)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local L = 3.6
		local head = S.part({ size = Vector3.new(3.2, 2.2, 2.2) * sz, color = cR, life = L })
		local capA = S.part({ size = Vector3.new(0.4, 2.4, 2.4) * sz, color = cY, life = L })
		local capB = S.part({ size = Vector3.new(0.4, 2.4, 2.4) * sz, color = cY, life = L })
		local st = { pos = G.pos(u) + UP * 3, sq = 0, spin = 0 }
		S.loop(function(dt)
			if not head.Parent then
				return false
			end
			st.spin = st.spin + 5 * (dt or 0.03)
			-- spiaccicata: piu' larga e piu' bassa (sq > 0), allungata in volo (sq < 0)
			local wide, low = 1 + st.sq * 0.6, 1 - st.sq * 0.5
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			head.Size = Vector3.new(3.2 * wide, 2.2 * low, 2.2 * wide) * sz
			head.CFrame = cf
			capA.Size = Vector3.new(0.4, 2.4 * low, 2.4 * wide) * sz
			capB.Size = capA.Size
			capA.CFrame = cf * CFrame.new(1.7 * wide * sz, 0, 0)
			capB.CFrame = cf * CFrame.new(-1.7 * wide * sz, 0, 0)
			return true
		end, L)
		S.say(u.model, "OPS!", cY, 0.6)
		S.show("label", st.pos + UP * 2, { tx = "SQUIT?", c = cR, size = 0.6 })
		local plan = {
			{ t = 0.55, arc = 5, dmg = 3, tx = "SQUIT!", r = 3.2 },
			{ t = 0.6, arc = 7, dmg = 3, tx = "SQUIT!", r = 3.2 },
			{ t = 0.9, arc = 18, dmg = 7, tx = "SQUIIIIIT!", r = 4.2 },
		}
		local function hop(i)
			if not (u.alive and head.Parent) then
				return
			end
			local h = plan[i]
			if not h then
				-- torna sul manico
				local from = st.pos
				S.anim(0.4, function(a)
					if u.alive then
						st.pos = from:Lerp(G.pos(u) + UP * 3, a) + UP * 4 * math.sin(a * math.pi)
					end
				end, function()
					S.say(u.model, "CLAC!", cR, 0.5)
					S.fade(head, 0.15)
					S.fade(capA, 0.15)
					S.fade(capB, 0.15)
				end)
				return
			end
			local P = S.ground((e.alive and G.pos(e)) or st.pos)
			S.warn(P, h.r * sz, h.t, c)
			local from = st.pos
			local to = P + UP * 1.1 * sz
			S.anim(h.t, function(a)
				st.pos = from:Lerp(to, a) + UP * (h.arc * 4 * a * (1 - a))
				st.sq = -0.35 * math.sin(a * math.pi)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = h.tx, c = cY, size = (i == 3) and 1.4 or 0.9 })
				S.fx("pop", { c = cR, pos = P + UP, r = h.r })
				S.hit(u, P, h.r * sz, h.dmg * k, { knock = (i == 3) and 22 or 4, up = (i == 3) and 10 or 3, stun = (i == 3) and 0.9 or 0.4, fx = item.fx, bag = w })
				if i == 3 then
					S.shake(P, 0.5)
				end
				-- la gelatina: si schiaccia e torna su
				S.anim(0.18, function(a)
					st.sq = (i == 3 and 1.2 or 0.8) * math.sin(a * math.pi)
				end, function()
					hop(i + 1)
				end)
			end)
		end
		G.after(0.15, function()
			hop(1)
		end, "squittio rimbalzi")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.squitT or 0) then
				return
			end
			bounce(ps, item, w)
		end,
	}
end
