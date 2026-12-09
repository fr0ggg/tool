-- TERGICRISTALLO (stella I, melee): le due spazzolate normali restano. Al primo colpo e poi ogni quarto,
-- dietro al nemico spuntano da terra due tergicristalli giganti. Prima lo SPRUZZO: due getti di liquido
-- azzurro bagnano il pavimento a ventaglio (e' l'avviso) e lo rallentano. Poi "SWISH... SWISH!": le due
-- spazzole passano sul ventaglio avanti e indietro e lo sbattono prima da una parte e poi dall'altra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local WASH = Color3.fromRGB(90, 190, 255)

	local function wipe(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WASH)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local L = 9 * sz
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local Y = UP * 2.2
		local wipers = {}
		for s = -1, 1, 2 do
			local piv = P + d * 4.5 * sz + side * s * 3 * sz
			wipers[#wipers + 1] = {
				piv = piv,
				cap = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), color = BLACK, mat = "Metal", life = 2.6 }),
				arm = S.part({ size = Vector3.new(0.35, 0.35, L), color = item.colors[2] or Color3.fromRGB(80, 80, 90), mat = "Metal", life = 2.6 }),
				blade = S.part({ size = Vector3.new(0.5, 0.9, L * 0.75), color = item.colors[1] or BLACK, mat = "Rubber", life = 2.6 }),
			}
		end
		local st = { th = 0, h = -4 }
		local function tipDir(th)
			return side * math.cos(th) - d * math.sin(th)
		end
		S.loop(function(dt, t)
			local w1 = wipers[1]
			if not w1.arm.Parent then
				return false
			end
			local v = tipDir(st.th)
			for i = 1, #wipers do
				local wp = wipers[i]
				local p0 = wp.piv + Y + UP * st.h
				wp.cap.CFrame = CFrame.new(p0) * CFrame.Angles(0, 0, math.pi / 2)
				wp.arm.CFrame = CFrame.lookAt(p0 + v * L / 2, p0 + v * L)
				wp.blade.CFrame = CFrame.lookAt(p0 + v * L * 0.6 + UP * 0.4, p0 + v * L)
			end
			return t < 2.5
		end, 2.6)
		S.anim(0.25, function(a)
			st.h = -4 * (1 - S.ease.out(a))
		end)
		-- lo spruzzo: il ventaglio bagnato e' l'avviso
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local mid = P + d * 4.5 * sz
			S.fx("cone", { c = c, dir = -d, from = mid + UP, range = L })
			S.show("smoke", mid + UP * 2, { c = c, n = 6 })
			S.say(mid + UP * 4, "SPRUZZ!", c, 0.6)
			S.warn(P, 5 * sz, 1.15, c)
			local list = S.targets(u.team, P, 5 * sz)
			for i = 1, #list do
				S.status(list[i].u, "slow", 1.6, 0.5, u)
			end
		end, "tergicristallo spruzzo")
		local function swish(t0, from, to, word, dmg, knock)
			G.after(t0, function()
				if not (u.alive and wipers[1].arm.Parent) then
					return
				end
				S.say(P + UP * 5, word, c, 0.4)
				local seen = {}
				S.anim(0.32, function(a)
					st.th = from + (to - from) * S.ease.inOut(a)
					local v = tipDir(st.th)
					if u.alive then
						for i = 1, #wipers do
							local p0 = wipers[i].piv + Y
							S.sweep(u, p0 + v * 1.5, p0 + v * L, 1.2, dmg * k, { knock = knock, fx = item.fx, bag = w }, seen)
						end
					end
				end)
			end, "tergicristallo swish")
		end
		swish(0.85, 0, math.pi, "SWISH...", 4, 22)
		G.after(1.15, function()
			if u.alive then
				S.warn(P, 5 * sz, 0.55, c)
			end
		end, "tergicristallo avviso")
		swish(1.7, math.pi, 0, "SWISH!", 5, 34)
		G.after(2.1, function()
			S.show("sparkle", P + UP * 2, { c = Color3.new(1, 1, 1), n = 10 })
			S.anim(0.35, function(a)
				st.h = -4 * a
			end)
		end, "tergicristallo via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			wipe(ps, item, w)
		end,
	}
end
