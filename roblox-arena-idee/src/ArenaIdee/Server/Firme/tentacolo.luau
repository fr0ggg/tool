-- TENTACOLO (stella F, colpo): il tentacolo gioca ad acchiapparello. Sotto il nemico compare un cerchio
-- viola che lo insegue sempre un passo indietro: quando si ferma, mezzo secondo dopo da li' spunta un
-- tentacolo che scatta in alto ("CUCU'!"). Tre tentativi uno dopo l'altro, ognuno piu' grosso: chi
-- resta fermo vola in aria. Se il terzo, il piu' grande, lo prende, lo avvolge ("PRESO!") e lo sbatte
-- a terra con le ventose appiccicose. Chi continua a muoversi lo vede sbucare a vuoto ("BLUP?").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 60, 190)
	local PINK = Color3.fromRGB(255, 150, 200)

	-- un tentacolo a 4 pezzi che sale, ondeggia e riaffonda
	local function tentacle(at, sc, col, dur, curl)
		local segs = {}
		for i = 1, 4 do
			local w = (1.5 - i * 0.25) * sc
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(w, 2.4 * sc, w), color = col, mat = "SmoothPlastic", life = dur + 0.2 })
		end
		local cup = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6) * sc, color = PINK, life = dur + 0.2 })
		S.anim(dur, function(a)
			local rise = math.min(1, a * dur / 0.15)
			local sink = math.min(1, (1 - a) * dur / 0.25)
			local h = math.min(rise, sink)
			local cf = CFrame.new(at - UP * (1 - h) * 8 * sc)
			for i = 1, 4 do
				local bend = math.sin(G.now() * 7 + i) * 0.18 + (curl and curl() or 0) * i * 0.25
				cf = cf * CFrame.Angles(bend, 0, bend * 0.5) * CFrame.new(0, 1.9 * sc, 0)
				if segs[i].Parent then
					segs[i].CFrame = cf
				end
			end
			if cup.Parent then
				cup.CFrame = cf * CFrame.new(0, 0.4 * sc, -0.4 * sc)
			end
		end, function()
			for i = 1, 4 do
				S.remove(segs[i])
			end
			S.remove(cup)
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local col = item.colors[1] or PURPLE
			local wc = G.fxColor(item.fx, PURPLE)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local e
			for n = 1, 3 do
				local lockAt = 0.25 + (n - 1) * 0.8
				G.after(lockAt, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					e = (e and e.alive) and e or S.enemy(u, 50)
					local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
					local r = (2.6 + n * 0.6) * sz
					S.warn(at, r, 0.6, wc)
					S.show("ring", at + UP * 0.2, { c = wc, r = r, dur = 0.6 })
					G.after(0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local sc = (0.8 + n * 0.25) * sz
						local caught = S.targets(u.team, at, r)
						local grabbed = n == 3 and caught[1] and caught[1].u
						local curl = 0
						tentacle(at, sc, col, grabbed and 1.3 or 0.9, function()
							return curl
						end)
						S.fx("uproot", { pos = at, r = r })
						if #caught == 0 then
							S.say(at + UP * (6 * sc), "BLUP?", PINK, 0.6)
							return
						end
						S.say(at + UP * (6 * sc), n < 3 and "CUCU'!" or "PRESO!", PINK, 0.7)
						S.hit(u, at, r, 6 * k, { knock = 8, up = grabbed and 0 or 35, fx = item.fx, bag = rec })
						if grabbed then
							-- lo avvolge, lo tiene su e lo sbatte giu'
							S.status(grabbed, "grab", 0.7, 1, u)
							S.anim(0.4, function(a)
								curl = a
							end)
							G.after(0.7, function()
								curl = -0.4
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", at + UP * 4, { tx = "SPLAT!", c = PINK, size = 1.3 })
								S.shake(at, 1)
								S.hitOne(u, grabbed, 8 * k, { knock = 50, stun = 0.8, fx = item.fx, bag = rec })
								S.status(grabbed, "glue", 1.2, 1, u)
								S.show("glyphs", at, { tx = "o", c = PINK, n = 8, mode = "burst", r = 3 })
							end, "tentacolo sbatte")
						end
					end, "tentacolo spunta")
				end, "tentacolo cerca")
			end
		end,
	}
end
