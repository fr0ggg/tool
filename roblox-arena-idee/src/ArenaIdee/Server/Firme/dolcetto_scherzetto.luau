-- DOLCETTO O SCHERZETTO (stella S, aura): corri piu' veloce e chi ti sta attorno si confonde, come sempre.
-- In piu' attorno al nemico girano tre SACCHETTI DI CARTA come nel gioco dei bussolotti: "QUALE SCEGLI?".
-- Si fermano: dal primo salta fuori una caramella che vola dritta da te, "DOLCETTO PER TE!". Gli altri due
-- sono lo scherzetto: si gonfiano d'aria come quando ci soffi dentro (i cerchi sono l'avviso) e scoppiano
-- uno dopo l'altro, "PAM!" e "PAAAM!", lasciandolo rintronato tra le cartacce svolazzanti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(200, 160, 110)
	local ORANGE = Color3.fromRGB(245, 140, 40)
	local PURPLE = Color3.fromRGB(150, 80, 200)
	local CANDY = Color3.fromRGB(255, 90, 150)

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
		local cP = item.colors[1] or ORANGE
		local cV = item.colors[2] or PURPLE
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local bags = {}
		for i = 1, 3 do
			local b = {}
			b.body = S.part({ size = Vector3.new(2, 2.4, 1.6), color = PAPER, mat = "Fabric", life = L })
			b.top = S.part({ size = Vector3.new(2.05, 0.6, 1.65), color = (i == 2) and cV or cP, mat = "Fabric", life = L })
			b.s = 1
			b.alive = true
			bags[i] = b
		end
		local candy = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = CANDY, transp = 1, life = L })
		-- ang = giro dei bussolotti, spd = velocita' del giro, rad = distanza dal nemico, rise = uscita da terra
		local st = { ang = 0, spd = 7, rad = 4.5, rise = 0 }
		S.loop(function(dt, t)
			if not bags[1].body.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			for i = 1, 3 do
				local b = bags[i]
				if b.alive then
					local a = st.ang + i * 2 * math.pi / 3
					local base = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.rad + UP * (2.4 * st.rise - 2.4)
					local hop = math.abs(math.sin(t * 10 + i)) * 0.5 * math.min(1, st.spd)
					local s = b.s
					local f = CFrame.new(base + UP * hop) * CFrame.Angles(0, -a, math.sin(t * 12 + i) * 0.08 * s)
					b.body.Size = Vector3.new(2 * s, 2.4 * s, 1.6 * s)
					b.top.Size = Vector3.new(2.05 * s, 0.6 * s, 1.65 * s)
					b.body.CFrame = f * CFrame.new(0, 1.2 * s, 0)
					b.top.CFrame = f * CFrame.new(0, 2.6 * s, 0) * CFrame.Angles(0, 0, math.sin(t * 7) * 0.15)
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(P + UP * 6, "QUALE SCEGLI?", cP, 0.8)
		local function pop(i, at, dmg, tx, size, opts)
			S.seq({
				{ at - 0.7, function()
					local b = bags[i]
					S.warn(P, (i == 3) and 4.5 or 3.8, 0.7, c)
					S.anim(0.65, function(a)
						b.s = 1 + 0.9 * S.ease.inOut(a) + math.sin(a * 40) * 0.05
					end)
				end },
				{ at, function()
					local b = bags[i]
					b.alive = false
					local where = b.body.Position
					S.remove(b.body, 0)
					S.remove(b.top, 0)
					if not u.alive then
						return
					end
					S.show("label", where + UP * 3, { tx = tx, c = cP, size = size })
					S.show("props", where, { c = PAPER, c2 = cV, n = 6 })
					S.fx("pop", { c = PAPER, pos = where, r = 4 })
					local _, list = S.hit(u, P, (i == 3) and 4.5 or 3.8, dmg, opts)
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", (i == 3) and 1.6 or 0.8, 1, u)
					end
				end },
			})
		end
		S.seq({
			{ 0.9, function()
				S.anim(0.25, function(a)
					st.spd = 7 * (1 - a)
					st.rad = 4.5 - 1.5 * a
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				local b = bags[1]
				b.alive = false
				local from = b.body.Position
				S.say(from, "DOLCETTO PER TE!", CANDY, 0.7)
				S.remove(b.body, 0.3)
				S.remove(b.top, 0.3)
				candy.Transparency = 0
				S.fly(candy, from + UP * 2, u.root.Position + UP * 1.5, 0.45, 4, function()
					S.remove(candy, 0)
					if u.alive then
						S.show("sparkle", u.root.Position, { c = CANDY, n = 6 })
					end
				end)
			end },
		})
		pop(2, 1.9, 4 * k, "PAM!", 1, { knock = 10, fx = item.fx, bag = bag })
		pop(3, 2.6, 9 * k, "PAAAM!", 1.4, { knock = 26, up = 10, fx = item.fx, bag = bag })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "dolcetto scherzetto")
		end,
	}
end
