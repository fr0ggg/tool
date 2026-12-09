-- COLEOTTERO TIGRE (stella N, move): corre e travolge come sempre. Ma il coleottero tigre e' cosi' veloce
-- che quando scatta non vede piu' niente! Ogni tanto fa lo SCATTO A OCCHI CHIUSI: sfreccia sulla corsia
-- accesa lasciando strisce verdi e oro, inchioda "SCRIII!" e si guarda intorno "DOVE SEI?" con le
-- antenne che girano come radar. Ritrova il nemico e riparte, tre volte, sempre piu' forte: al terzo
-- scatto lo travolge in pieno e si mette in posa: "PRESO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 200, 90)
	local GOLD = Color3.fromRGB(255, 200, 50)

	local function sprints(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or GREEN
		local cB = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cB)
		local h = S.height(model)
		S.hold(me, 3.4)
		local st = { radar = 0 }
		local ants = {}
		for i = 1, 2 do
			ants[i] = S.part({ size = Vector3.new(0.1, 0.1, h * 0.7), color = cB, neon = true, life = 3.4 })
		end
		S.loop(function(dt)
			if not (ants[1].Parent and me.alive) then
				return false
			end
			st.radar = st.radar * 0.97
			local cf = S.face(me.pos, me.facing)
			for i = 1, 2 do
				local sg = i == 1 and -1 or 1
				local sw = math.sin(G.now() * 25 + i) * st.radar
				ants[i].CFrame = cf * CFrame.new(sg * h * 0.15, h * 0.7, -h * 0.5) * CFrame.Angles(0.6, sg * 0.4 + sw, 0) * CFrame.new(0, 0, -h * 0.35)
			end
			return true
		end, 3.4)
		S.say(model, "PRONTI...", cB, 0.5)
		local function sprint(at, n)
			local P, d, from
			G.after(at, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				from = me.pos
				P = S.ground(G.pos(t))
				d = G.flatDir(from, P)
				me.facing = d
				S.fx("line", { c = c, from = from + UP * 0.2, to = P + d * 3 + UP * 0.2, w = 1.6 })
				S.warn(P, 2.4, 0.55, c)
			end, "tigre mira")
			G.after(at + 0.55, function()
				if not (P and me.alive and S.alive(rec)) then
					return
				end
				local Z = S.ground(P + d * 3)
				local seen = {}
				local last = from + UP
				local big = n == 3
				for j = 1, 2 do
					local sg = j == 1 and -1 or 1
					local mid = from:Lerp(Z, 0.5) + Vector3.new(-d.Z, 0, d.X) * sg * 0.5 + UP * 0.15
					S.part({ size = Vector3.new(0.25, 0.1, (Z - from).Magnitude), color = j == 1 and cA or cB, neon = true, life = 0.7, cf = S.face(mid, d) })
				end
				S.anim(0.22, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(from:Lerp(Z, a))
					me.pos = p
					me.facing = d
					S.sweep(me, last, p + UP, 2, (big and 6 or 3) * k, { knock = big and 42 or 10, up = big and 8 or 0, fx = item.fx, bag = rec }, seen)
					last = p + UP
				end, function()
					if not me.alive then
						return
					end
					S.show("label", Z + UP * 3, { tx = big and "PRESO!" or "SCRIII!", c = big and cB or cA, size = big and 1.2 or 0.8 })
					S.show("smoke", Z, { c = Color3.fromRGB(220, 210, 180), n = 3 })
					if not big then
						st.radar = 1
						S.say(model, "DOVE SEI?", cA, 0.4)
					end
				end)
			end, "tigre scatto")
		end
		sprint(0.15, 1)
		sprint(1.15, 2)
		sprint(2.15, 3)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7.5,
				range = 30,
				pause = 3.2,
				fn = function(me, t)
					return sprints(me, t, rec)
				end,
			}
		end,
	}
end
