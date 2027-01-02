-- STANDBY (stella L, aura): il sonno contagioso attorno a te resta. In piu' sotto il nemico si accende la
-- lucina blu del computer addormentato, che "respira" piano: "zzz...". Sopra di lui scende un TASTO gigante
-- della tastiera: "PREMI UN TASTO...". Il tasto si abbassa due volte (il cerchio e' l'avviso), "CLAC!" e
-- "CLAC!!", e alla seconda pressione il computer si sveglia di colpo: "SVEGLIA!", e il nemico vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(30, 40, 90)
	local NEON = Color3.fromRGB(80, 170, 255)
	local KEY = Color3.fromRGB(70, 72, 80)
	local TOP = Color3.fromRGB(110, 112, 122)

	local function press(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cN = item.colors[2] or NEON
		local cD = item.colors[1] or NIGHT
		local c = G.fxColor(item.fx, cN)
		local P = S.ground(G.pos(e))
		local L = 2.9
		local led = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 9, 9), color = cN, neon = true, transp = 0.7, life = L, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		local body = S.part({ size = Vector3.new(4.6, 1.6, 4.6) * sz, color = cD:Lerp(KEY, 0.6), life = L })
		local cap = S.part({ size = Vector3.new(3.6, 0.7, 3.6) * sz, color = TOP, life = L })
		local mark = S.part({ size = Vector3.new(1.4, 0.15, 0.4) * sz, color = cN, neon = true, life = L })
		local st = { y = 16, wake = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			-- la lucina respira lenta, poi al risveglio resta accesa
			if not st.ledOff and led.Parent then
				led.Transparency = math.max(0.15, 0.85 - 0.5 * (0.5 + 0.5 * math.sin(t * 3)) - st.wake)
			end
			local cf = CFrame.new(P + UP * (st.y + 0.8 * sz)) * CFrame.Angles(0, t * 0.4, 0)
			body.CFrame = cf
			cap.CFrame = cf * CFrame.new(0, 1.1 * sz, 0)
			mark.CFrame = cf * CFrame.new(0, 1.5 * sz, 0.9 * sz)
			return true
		end, L)
		S.show("glyphs", P + UP * 3, { tx = "zZ", c = cN, mode = "rise", n = 6, dur = 1.2 })
		S.say(P + UP * 10, "PREMI UN TASTO...", cN, 0.9)
		S.anim(0.4, function(a)
			st.y = 16 - 9 * S.ease.out(a)
		end)
		S.warn(P, 3.5 * sz, 0.85, c)
		local function slam(n)
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				st.y = 7 * (1 - a * a)
			end, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 4 })
				if n == 1 then
					S.show("label", P + UP * 6, { tx = "CLAC!", c = cN, size = 1 })
					S.hit(u, P, 3.5 * sz, 5 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = bag })
					S.warn(P, 4.5 * sz, 0.85, c)
					S.anim(0.35, function(a)
						st.y = 7 * S.ease.out(a)
					end)
				else
					st.wake = 1
					S.show("label", P + UP * 7, { tx = "CLAC!!", c = cN, size = 1.3 })
					S.show("label", P + UP * 11, { tx = "SVEGLIA!", c = Color3.fromRGB(255, 255, 255), size = 1.5 })
					S.show("ring", P + UP * 0.5, { c = cN, r = 5, n = 3 })
					S.shake(P, 0.5)
					S.hit(u, P, 4.5 * sz, 8 * k, { knock = 30, up = 14, fx = item.fx, bag = bag })
					G.after(0.35, function()
						S.anim(0.4, function(a)
							st.y = 18 * a * a
						end)
						st.ledOff = true
					S.fade(led, 0.5)
					end, "standby")
				end
			end)
		end
		S.seq({
			{ 0.75, function()
				slam(1)
			end },
			{ 1.75, function()
				slam(2)
			end },
			{ 2.5, function()
				if body.Parent then
					S.fade(body, 0.3)
					S.fade(cap, 0.3)
					S.fade(mark, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			press(ps, item)
		end,
	}
end
