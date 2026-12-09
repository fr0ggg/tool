-- TELEGRAMMA (stella S, shoot): i messaggi-lampo che stordiscono restano. Al primo colpo e poi ogni sei,
-- da te si srotola per terra una striscia di carta gialla del telegrafo fino al nemico, e le parole ci
-- corrono sopra ticchettando: "ATTENTO", "ARRIVA", "UN TIMBRO". Dopo ogni parola arriva lo "STOP": sopra di
-- lui cala un TIMBRO rosso gigante (il cerchio avvisa), "STOP!", e lui si ferma davvero, con la scritta
-- stampata per terra. Il terzo timbro e' enorme: "FINE STOP!". Poi la striscia si riavvolge da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 225, 110)
	local INK = Color3.fromRGB(205, 35, 40)
	local WOOD = Color3.fromRGB(120, 75, 45)
	local MSG = {
		{ w = "ATTENTO", r = 3.5, dmg = 3, stun = 0.4, s = 1, tx = "STOP!" },
		{ w = "ARRIVA", r = 3.5, dmg = 3, stun = 0.4, s = 1, tx = "STOP!" },
		{ w = "UN TIMBRO", r = 5, dmg = 8, stun = 0.8, s = 1.5, tx = "FINE STOP!" },
	}

	local function send(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PAPER
		local c = G.fxColor(item.fx, INK)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = O + d * 2 + UP * 0.12
		local len = (P - O).Magnitude + 3
		local L = 3.7
		local tape = S.part({ size = Vector3.new(1.4, 0.1, 0.2), color = cP, mat = "Fabric", life = L })
		local block = S.part({ size = Vector3.new(3.6, 1, 3.6), color = WOOD, mat = "Wood", transp = 1, life = L })
		local pad = S.part({ size = Vector3.new(3.4, 0.3, 3.4), color = c, transp = 1, life = L })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.9, 0.9), color = WOOD, mat = "Wood", transp = 1, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c, transp = 1, life = L })
		local st = { len = 0.2, sp = P + UP * 12, s = 1 }
		S.loop(function(dt, t)
			if not tape.Parent then
				return false
			end
			tape.Size = Vector3.new(1.4, 0.1, math.max(0.2, st.len))
			tape.CFrame = CFrame.lookAt(A + d * (st.len / 2), A + d * (st.len + 0.01))
			local s = st.s
			local SC = S.face(st.sp, d)
			block.Size = Vector3.new(3.6, 1, 3.6) * s
			pad.Size = Vector3.new(3.4 * s, 0.3, 3.4 * s)
			knob.Size = Vector3.new(1.6, 1.6, 1.6) * s
			pad.CFrame = SC * CFrame.new(0, 0.15, 0)
			block.CFrame = SC * CFrame.new(0, 0.3 + 0.5 * s, 0)
			handle.CFrame = SC * CFrame.new(0, 0.8 + 2 * s, 0) * CFrame.Angles(0, 0, math.pi / 2)
			knob.CFrame = SC * CFrame.new(0, 1 + 3.3 * s, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.len = len * S.ease.out(a)
		end)
		S.say(u.model, "TELEGRAMMA URGENTE!", cP, 0.7)
		for i = 1, 3 do
			local m = MSG[i]
			local T = 0.35 + (i - 1) * 0.8
			local Pi = P
			G.after(T, function()
				if not u.alive then
					return
				end
				if e.alive then
					Pi = S.ground(G.pos(e))
				end
				S.say(A + d * (len * 0.45) + UP * 2, m.w, cP, 0.6)
				S.show("label", A + d * (len * 0.25) + UP * 1.5, { tx = "TIC TIC", c = WOOD, size = 0.5 })
				S.warn(Pi, m.r, 0.65, c)
				st.s = m.s
				for _, p in ipairs({ block, pad, handle, knob }) do
					p.Transparency = 0
				end
				S.anim(0.55, function(a)
					st.sp = Pi + UP * (12 - 3 * a)
				end)
			end, "telegramma parola")
			G.after(T + 0.3, function()
				S.say(Pi + UP * 7, "STOP", c, 0.4)
			end, "telegramma stop")
			G.after(T + 0.6, function()
				local top = st.sp
				S.anim(0.1, function(a)
					st.sp = top:Lerp(Pi, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.hit(u, Pi, m.r, m.dmg * k, { knock = 4, stun = m.stun, fx = item.fx, bag = w })
					S.show("label", Pi + UP * 6, { tx = m.tx, c = c, size = 0.8 + 0.3 * m.s })
					S.shake(Pi, 2 * m.s)
					local mark = S.part({ size = Vector3.new(3.2 * m.s, 0.06, 3.2 * m.s), color = c, transp = 0.2, life = 1.6, cf = S.face(Pi + UP * 0.05, d) })
					S.fade(mark, 1.5)
					S.anim(0.2, function(a)
						st.sp = Pi + UP * 9 * a
					end)
				end)
			end, "telegramma timbro")
		end
		S.seq({
			{ 2.9, function()
				for _, p in ipairs({ block, pad, handle, knob }) do
					S.fade(p, 0.3)
				end
				S.anim(0.4, function(a)
					st.len = len * (1 - a)
				end)
			end },
			{ 3.35, function()
				S.fade(tape, 0.2)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() - (w.tgT or -10) < 3.5 then
				return
			end
			w.tgT = G.now()
			G.after(0.1, function()
				send(ps, item, w)
			end, "telegramma")
		end,
	}
end
