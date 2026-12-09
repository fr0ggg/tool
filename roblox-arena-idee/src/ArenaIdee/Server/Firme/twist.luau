-- TWIST (stella K, force): il vortice del twist che si porta via i nemici resta. Al primo colpo e poi
-- ogni quattro, sopra il nemico compare una SCARPA DA BALLO gigante a due colori che ancheggia a ritmo
-- ("TWIST! TWIST!") e scende a scatti, girando sulla punta come si fa nel ballo (il cerchio e' l'avviso).
-- All'ultimo passo pesta giu' e ruota sul posto: "SCHIAC!", chi e' sotto resta stordito e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 190)
	local BLUE = Color3.fromRGB(110, 190, 255)
	local SOLE = Color3.fromRGB(40, 35, 40)
	local LACE = Color3.fromRGB(250, 250, 250)

	local function shoe(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.twistBusy = G.now() + 3
		local k = S.mul(item)
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, c1)
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local L = 2.9
			local sole = S.part({ size = Vector3.new(3.2, 0.5, 7), color = SOLE, life = L })
			local upper = S.part({ size = Vector3.new(3, 1.8, 4.2), color = c1, life = L })
			local toe = S.part({ shape = "Ball", size = Vector3.new(3, 2.2, 3), color = c2, life = L })
			local heel = S.part({ size = Vector3.new(2.4, 1.2, 1), color = SOLE, life = L })
			local lace = S.part({ size = Vector3.new(2, 0.2, 1.6), color = LACE, life = L })
			local st = { h = 12, yaw = 0, spin = 0 }
			S.loop(function(dt, t)
				if not sole.Parent then
					return false
				end
				local tw = math.sin(t * 13) * 0.55 + st.spin
				-- gira attorno alla punta (davanti), come il piede nel twist
				local pivot = S.face(P + UP * (st.h + 0.25), d) * CFrame.Angles(0, tw, 0)
				local base = pivot * CFrame.new(0, 0, 1.6)
				sole.CFrame = base
				upper.CFrame = base * CFrame.new(0, 1.15, 0.6)
				toe.CFrame = base * CFrame.new(0, 0.9, -1.9)
				heel.CFrame = base * CFrame.new(0, -0.7, 3)
				lace.CFrame = base * CFrame.new(0, 2.1, -0.2) * CFrame.Angles(0.2, 0, 0)
				return t < L
			end, L)
			S.say(u.model, "TWIST! TWIST!", c, 0.9)
			S.show("glyphs", u.model, { tx = "♪♫", c = c2, n = 8 })
			S.warn(P, 4, 1.6, c)
			local function stepDown(to, dur)
				local from = st.h
				S.anim(dur, function(a)
					st.h = from + (to - from) * S.ease.out(a)
				end)
			end
			S.seq({
				{ 0, function() stepDown(7, 0.4) end },
				{ 0.6, function()
					stepDown(4, 0.25)
					S.show("label", P + UP * 9, { tx = "TWIST!", c = c2, size = 0.8 })
				end },
				{ 0.85, function()
					if not u.alive then
						return
					end
					S.show("ring", P + UP, { c = c2, r = 4, dur = 0.3 })
					S.hit(u, P, 4, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
				end },
				{ 1.1, function()
					stepDown(2.2, 0.25)
					S.show("label", P + UP * 8, { tx = "...E TWIST!", c = c1, size = 0.9 })
				end },
				{ 1.6, function()
					stepDown(0, 0.12)
				end },
				{ 1.72, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SCHIAC!", c = c1, size = 1.4 })
					S.shake(P, 0.6)
					S.fx("poof", { c = c2, pos = P, r = 4 })
					local _, list = S.hit(u, P, 4, 9 * k, { knock = 18, stun = 0.5, fx = item.fx, bag = w })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
					-- pestata finale: la scarpa ruota sul posto due volte
					S.anim(0.5, function(a)
						st.spin = a * math.pi * 4
					end)
				end },
				{ 2.3, function()
					stepDown(10, 0.4)
					S.say(P + UP * 5, "CHE RITMO!", c2, 0.6)
				end },
				{ 2.5, function()
					S.fade(sole, 0.3)
					S.fade(upper, 0.3)
					S.fade(toe, 0.3)
					S.fade(heel, 0.3)
					S.fade(lace, 0.3)
				end },
			})
		end, "twist")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.twistBusy or 0) then
				return
			end
			shoe(ps, item, w)
		end,
	}
end
