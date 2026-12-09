-- CORTEO (stella K, summon): una sfilata di festa avanza e travolge come sempre. Ogni tanto chi apre il
-- corteo diventa il TAMBURO MAGGIORE: alza il bastone col pompon e lo fa roteare ("UN, DUE... HOP!"),
-- mentre gli altri si fermano e suonano "PA-RA-PAM!". Il bastone vola altissimo girando e ricade sul
-- nemico (prima si accende il cerchio): "TOC!" e una pioggia di coriandoli. Poi rimbalza in mano a lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 200, 60)
	local WHITE = Color3.fromRGB(245, 245, 245)

	local function baton(me, t, rec)
		if (rec.bastoneAt or 0) > G.now() or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.bastoneAt = G.now() + 7
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or Color3.fromRGB(230, 50, 50)
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		local P = S.ground(G.pos(t))
		local T = 2.9
		local stick = S.part({ size = Vector3.new(0.25, 4.5, 0.25), color = WHITE, mat = "Metal", life = T })
		local pom = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cP, life = T })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, mat = "Metal", life = T })
		local st = { mode = "twirl", pos = me.pos, spin = 0 }
		S.loop(function(dt, tt)
			if not stick.Parent then
				return false
			end
			if st.mode == "twirl" and me.alive then
				local f = me.facing or Vector3.new(0, 0, -1)
				st.pos = me.pos + UP * 4.5 + f * 1.2
				st.spin = st.spin + dt * 14
			else
				st.spin = st.spin + dt * 18
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.spin, 0, st.spin * 0.3)
			stick.CFrame = cf
			pom.CFrame = cf * CFrame.new(0, 2.4, 0)
			tip.CFrame = cf * CFrame.new(0, -2.3, 0)
			return true
		end, T)
		S.hold(me, 1.6)
		S.say(me.model, "UN, DUE... HOP!", c, 0.9)
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o ~= me and o.alive and not o.busy and o.model and o.model.Parent then
				S.hold(o, 1.2)
				o.facing = G.flatDir(o.pos, P)
				if i <= 3 then
					S.say(o.model, "PA-RA-PAM!", cP, 0.9)
				end
			end
		end
		S.warn(P, 3.5, 1.35, c)
		-- il lancio
		G.after(0.5, function()
			if not S.alive(rec) then
				return
			end
			st.mode = "fly"
			local from = st.pos
			S.anim(0.85, function(a)
				st.pos = from:Lerp(P + UP * 2, a) + UP * (16 * 4 * a * (1 - a))
			end, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = c, size = 1.2 })
				S.show("confetti", P + UP * 4, { n = 30 })
				S.fx("pop", { c = c, pos = P + UP, r = 4 })
				S.hit(me, P, 3.5, 7 * k, { knock = 14, up = 18, stun = 0.6, fx = item.fx, bag = rec })
				local back = st.pos
				S.anim(0.6, function(a)
					if me.alive then
						st.pos = back:Lerp(me.pos + UP * 4.5, a) + UP * (6 * 4 * a * (1 - a))
					end
				end, function()
					st.mode = "twirl"
					if me.model and me.model.Parent then
						S.say(me.model, "PRESO!", c, 0.6)
					end
				end)
			end)
		end, "corteo lancio")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 0.6,
				next = G.now() + 0.8,
				fn = function(me, t)
					return baton(me, t, rec)
				end,
			}
		end,
	}
end
