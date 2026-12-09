-- RIMPICCIOLIRSI (stella C, potere): diventi minuscolo e veloce come col potere normale ("PIIIC!"), e
-- dietro di te resta una scia di scintille verde acqua. Quando un nemico e' vicino, una scintillina
-- (il "te" minuscolo) sfreccia fra i suoi piedi e ci gira attorno due volte lasciando un anello di
-- filo luminoso alle caviglie: l'anello si stringe piano (l'avviso, "OCCHIO AI PIEDI!"), poi ZAC! il
-- filo tira e il nemico inciampa ("PATAPUM!"): fa un capitombolo in avanti ed e' rallentato.
-- Al massimo tre sgambetti. Finale "TORNO GRANDE!": torni normale e chi ti stava addosso rimbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEAL = Color3.fromRGB(80, 230, 210)
	local THREAD = Color3.fromRGB(240, 255, 250)

	-- un anello di filo (6 pezzetti) attorno ai piedi del bersaglio che si stringe in "secs" secondi
	local function lasso(o, c, secs, done)
		local segs = {}
		for i = 1, 6 do
			segs[i] = S.part({ size = Vector3.new(0.18, 0.18, 1.6), color = c, neon = true, life = secs + 0.4 })
		end
		S.anim(secs, function(a)
			if not o.alive then
				return
			end
			local p = S.ground(G.pos(o)) + UP * 0.3
			local r = 3.2 - 2.1 * S.ease.inOut(a)
			for i = 1, 6 do
				local ang = (i / 6) * math.pi * 2 + a * 5
				local q = p + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
				if segs[i].Parent then
					segs[i].Size = Vector3.new(0.18, 0.18, r * 1.1)
					segs[i].CFrame = CFrame.lookAt(q, q + Vector3.new(-math.sin(ang), 0, math.cos(ang)))
				end
			end
		end, function()
			for i = 1, 6 do
				S.remove(segs[i])
			end
			if done then
				done()
			end
		end)
	end

	local function shrink(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or TEAL)
		local time = math.clamp((item.p and item.p.time) or 8, 5, 8) - 0.5
		S.say(u.model, "PIIIC!", c, 0.8)
		S.show("sparkle", u, { c = c, n = 10 })

		local trips, last, tripped, busy = 0, -9, {}, false
		local trail = 0
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > time then
				return false
			end
			-- scia di scintille (poche: una ogni 0,35 s)
			trail = trail + dt
			if trail > 0.35 then
				trail = 0
				S.part({ size = Vector3.new(0.35, 0.35, 0.35), shape = "Ball", pos = S.ground(G.pos(u)) + UP * 0.3, color = c, neon = true, transp = 0.3, life = 0.6 })
			end
			if busy or trips >= 3 or t - last < 1.8 then
				return true
			end
			local o = S.enemy(u, 18)
			if not o or (tripped[o] or 0) >= 2 then
				return true
			end
			busy = true
			last = t
			trips = trips + 1
			tripped[o] = (tripped[o] or 0) + 1
			-- la scintillina corre ai suoi piedi e ci gira attorno
			local spark = S.part({ size = Vector3.new(0.6, 0.6, 0.6), shape = "Ball", color = THREAD, neon = true, life = 1.8 })
			local from = S.ground(G.pos(u)) + UP * 0.4
			S.anim(1.3, function(a)
				if not (spark.Parent and o.alive) then
					return
				end
				local p = S.ground(G.pos(o)) + UP * 0.4
				if a < 0.35 then
					spark.CFrame = CFrame.new(from:Lerp(p, a / 0.35))
				else
					local ang = (a - 0.35) / 0.65 * math.pi * 4
					spark.CFrame = CFrame.new(p + Vector3.new(math.cos(ang) * 2.4, 0, math.sin(ang) * 2.4))
				end
			end, function()
				S.remove(spark)
			end)
			S.seq({
				{ 0.45, function()
					if not o.alive then
						busy = false
						return
					end
					S.say(o.model, "OCCHIO AI PIEDI!", THREAD, 0.9)
					S.warn(S.ground(G.pos(o)), 3.5, 0.8, c)
					lasso(o, THREAD, 0.85, function()
						busy = false
						if not (o.alive and u.alive) then
							return
						end
						local p = G.pos(o)
						local fwd = G.flatDir(G.pos(u), p)
						S.hitOne(u, o, 6 * k, { knock = 0, bag = bag })
						G.knock(o, fwd * 25 + UP * 32)
						S.status(o, "slow", 1.5, 0.5, u)
						S.show("label", p + UP * 3, { tx = "PATAPUM!", c = c })
						S.show("props", S.ground(p), { c = THREAD, n = 5, mode = "cyl" })
						S.fx("thud", { pos = S.ground(p), r = 3 })
					end)
				end },
			})
			return true
		end, time + 0.5)

		-- finale: torni grande, chi ti sta addosso rimbalza
		S.seq({
			{ time - 0.7, function()
				if u.alive and u.root then
					S.say(u.model, "TORNO GRANDE!", c, 0.9)
					S.warn(S.ground(G.pos(u)), 7, 0.7, c)
				end
			end },
			{ time, function()
				if not (u.alive and u.root) then
					return
				end
				local p = S.ground(G.pos(u))
				S.show("ring", p, { c = c, r = 7 })
				S.fx("pop", { pos = p + UP * 2, r = 4, c = c })
				local n, list = S.hit(u, p, 7, 5 * k, { knock = 0, bag = bag })
				for i = 1, #list do
					local o = list[i].u
					G.knock(o, G.flatDir(p, G.pos(o)) * 45 + UP * 20)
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
			shrink(ps, item)
		end,
	}
end
