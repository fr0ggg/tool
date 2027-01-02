-- NINNA NANNA (stella P, aura): chi ti sta attorno si addormenta di colpo, come sempre. In piu' le note
-- della ninna nanna si cuciono in una COPERTINA blu tutta stelle che scende piano sul nemico (il cerchio e'
-- l'avviso) e gli si rimbocca addosso, "RIMBOCCA... RIMBOCCA...". Sotto la coperta lui russa: "RONF...",
-- e la coperta si gonfia e si sgonfia a ogni respiro, sempre di piu', finche' il RONFONE finale la gonfia
-- come un pallone: "RONFFFF!", la coperta scoppia in una pioggia di stelline e lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(35, 50, 120)
	local SKY = Color3.fromRGB(150, 205, 255)
	local STAR = Color3.fromRGB(255, 235, 120)

	local function lull(ps, item)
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
		local cS = item.colors[1] or SKY
		local cN = item.colors[2] or NIGHT
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local L = 2.6
		local quilt = S.part({ size = Vector3.new(6, 0.4, 6), color = cN, mat = "Fabric", life = L })
		local puff = S.part({ shape = "Ball", size = Vector3.new(5, 2, 5), color = cN, mat = "Fabric", transp = 1, life = L })
		local stars = {}
		for i = 1, 4 do
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = STAR, neon = true, life = L })
		end
		-- st.y = altezza della coperta, st.fold = angoli rimboccati, st.breath = quanto si gonfia
		local st = { y = 14, fold = 0, breath = 0, big = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and quilt.Parent) then
				return false
			end
			local sway = (st.y > 1) and math.sin(t * 3) * 0.25 or 0
			local s = 6 * (1 - 0.25 * st.fold)
			local b = st.breath * (0.5 + 0.5 * math.sin(t * 5)) + st.big
			local top = P + UP * (3.2 + st.y + b * 0.8)
			quilt.Size = Vector3.new(s, 0.4, s)
			quilt.CFrame = CFrame.new(top) * CFrame.Angles(sway, t * 0.3, sway * 0.5)
			if st.y <= 1 then
				puff.Transparency = 0
				puff.Size = Vector3.new(s, 1.5 + b * 2, s)
				puff.CFrame = CFrame.new(P + UP * (2.2 + b * 0.5))
			end
			for i = 1, 4 do
				local ang = t * 0.3 + i * math.pi / 2 + math.pi / 4
				stars[i].CFrame = CFrame.new(top + Vector3.new(math.cos(ang) * s * 0.35, 0.3, math.sin(ang) * s * 0.35))
			end
			return true
		end, L)
		S.say(u.model, "FAI LA NANNA...", cS, 0.8)
		S.show("glyphs", P + UP * 8, { tx = "♪", c = cS, n = 6, mode = "rain" })
		S.warn(P, 4, 0.6, c)
		S.anim(0.6, function(a)
			st.y = 14 * (1 - S.ease.out(a))
		end, function()
			st.y = 0
			if not u.alive then
				return
			end
			S.say(P + UP * 6, "RIMBOCCA... RIMBOCCA...", cS, 0.7)
			S.hit(u, P, 4, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
			S.anim(0.4, function(a)
				st.fold = a
			end)
		end)
		S.seq({
			{ 0.95, function()
				st.breath = 0.6
				S.show("label", P + UP * 6, { tx = "RONF...", c = cS, size = 0.8 })
				S.show("glyphs", P + UP * 4, { tx = "Z", c = cS, n = 4, mode = "rise" })
			end },
			{ 1.2, function()
				st.breath = 1.1
				S.show("label", P + UP * 7, { tx = "RONF... RONF...", c = cS, size = 0.9 })
				if u.alive then
					-- la coperta segue chi si sveglia e scappa: la mira si blocca qui
					if e.alive then
						P = S.ground(G.pos(e))
					end
					S.warn(P, 4.5, 0.7, c)
				end
			end },
			{ 1.6, function()
				st.breath = 0
				S.anim(0.3, function(a)
					st.big = 2.5 * a
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "RONFFFF!", c = STAR, size = 1.5 })
				S.show("confetti", P + UP * 3, { c = STAR, c2 = cS, n = 16 })
				S.show("sparkle", P + UP * 2, { c = STAR, n = 10 })
				S.fx("poof", { c = cN, pos = P + UP * 2, r = 4 })
				S.hit(u, P, 4.5, 8 * k, { knock = 6, up = 16, fx = item.fx, bag = bag })
				st.on = false
				S.remove(quilt)
				S.remove(puff)
				for i = 1, 4 do
					S.fly(stars[i], stars[i].Position, stars[i].Position + Vector3.new(math.random(-6, 6), 6, math.random(-6, 6)), 0.5, 2, function()
						S.fade(stars[i], 0.2)
					end)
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
			lull(ps, item)
		end,
	}
end
