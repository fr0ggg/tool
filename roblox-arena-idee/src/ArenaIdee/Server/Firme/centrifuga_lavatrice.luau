-- CENTRIFUGA DELLA LAVATRICE (stella N, aura): giri come sempre e chi ti tocca esce frastornato. In piu'
-- SEI TU IL CESTELLO: attorno a te girano un calzino, una maglietta e un asciugamano bagnati, sempre piu'
-- veloci, e il contagiri sale "400... 800... 1400!". A ogni scatto un panno si stacca e vola sul nemico
-- (cerchio d'avviso): "SCIAF!". A 1400 giri l'asciugamano lo avvolge e lo strizza: "STRIZZATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(120, 200, 255)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function spin(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		local L = 3.8
		local cloths = {
			{ p = S.part({ size = Vector3.new(0.7, 0.4, 2), color = item.colors[2] or Color3.fromRGB(80, 120, 230), mat = "Fabric", life = L }) },
			{ p = S.part({ size = Vector3.new(2.2, 2, 0.3), color = Color3.fromRGB(250, 250, 250), mat = "Fabric", life = L }) },
			{ p = S.part({ size = Vector3.new(3, 1.8, 0.3), color = Color3.fromRGB(255, 200, 90), mat = "Fabric", life = L }) },
		}
		local st = { ang = 0, w = 3 }
		S.loop(function(dt, t)
			if not (u.alive and u.root and cloths[3].p.Parent) then
				return false
			end
			st.ang = st.ang + dt * st.w
			local C = G.pos(u) + UP * 1.5
			for i = 1, 3 do
				local cl = cloths[i]
				if not cl.free and cl.p.Parent then
					local a = st.ang + i * 2 * math.pi / 3
					local o = Vector3.new(math.cos(a), 0, math.sin(a)) * 4.2
					cl.p.CFrame = CFrame.lookAt(C + o + UP * math.sin(t * 6 + i) * 0.4, C + o * 2)
				end
			end
			return t < L
		end, L)
		S.show("meter", u, { tx = "GIRI", c = c, dur = 2.2 })
		S.say(u.model, "SONO IL CESTELLO!", c, 0.8)
		local P = nil
		local function aim()
			local e = S.enemy(u, 45)
			P = S.ground(e and G.pos(e) or S.front(u, 14))
			return P
		end
		-- un panno parte dal giro e vola sul nemico (avviso prima)
		local function fling(i, tWarn, rpm, dmg, last)
			G.after(tWarn, function()
				if not (u.alive and u.root) then
					return
				end
				st.w = st.w + 4
				local T = aim()
				S.show("label", G.pos(u) + UP * 7, { tx = rpm, c = c, size = 1 })
				S.warn(T, last and 4 or 3.2, 0.65, c)
				G.after(0.2, function()
					local cl = cloths[i]
					if not (cl.p.Parent and u.alive) then
						return
					end
					cl.free = true
					S.fly(cl.p, cl.p.Position, T + UP * 2, 0.45, 4, function()
						if not u.alive then
							S.fade(cl.p, 0.2)
							return
						end
						S.show("props", T + UP * 2, { mode = "ball", c = WATER, n = 8, size = 0.35 })
						if not last then
							S.show("label", T + UP * 5, { tx = "SCIAF!", c = WATER, size = 0.9 })
							S.hit(u, T, 3.2, dmg * k, { knock = 10, fx = item.fx, bag = bag })
							S.fade(cl.p, 0.3)
							return
						end
						-- l'asciugamano avvolge e strizza
						S.remove(cl.p)
						S.say(T + UP * 6, "AVVOLTO!", Color3.fromRGB(255, 200, 90), 0.6)
						local _, got = S.hit(u, T, 4, dmg * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
						local wrap = S.part({ shape = "Cylinder", size = Vector3.new(4, 3, 3), color = Color3.fromRGB(255, 200, 90), mat = "Fabric", life = 1.2, cf = CFrame.new(T + UP * 2) * VERT })
						S.warn(T, 4, 0.65, WATER)
						S.anim(0.65, function(a)
							if wrap.Parent then
								wrap.Size = Vector3.new(4 - a, 3 - a * 1.2, 3 - a * 1.2)
								wrap.CFrame = CFrame.new(T + UP * 2) * CFrame.Angles(0, a * 9, 0) * VERT
							end
						end, function()
							S.fade(wrap, 0.3)
							if not u.alive then
								return
							end
							S.show("label", T + UP * 6, { tx = "STRIZZATO!", c = WATER, size = 1.3 })
							S.show("props", T + UP * 3, { mode = "ball", c = WATER, c2 = Color3.new(1, 1, 1), n = 14, size = 0.4 })
							S.hit(u, T, 4, 7 * k, { knock = 14, up = 16, fx = item.fx, bag = bag })
							for n = 1, #got do
								S.status(got[n].u, "confuse", 1.5, 1, u)
							end
						end)
					end)
				end, "centrifuga panno")
			end, "centrifuga giri")
		end
		fling(1, 0.3, "400", 4, false)
		fling(2, 0.9, "800", 5, false)
		fling(3, 1.5, "1400!", 5, true)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				spin(ps, item)
			end, "centrifuga_lavatrice")
		end,
	}
end
