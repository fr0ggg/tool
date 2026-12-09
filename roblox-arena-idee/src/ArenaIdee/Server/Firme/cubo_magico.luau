-- CUBO MAGICO (stella D, lancio): un cubo rompicapo fatto di otto cubetti fluttua davanti a te e
-- comincia a girare le sue facce da solo, sempre piu' veloce ("CLIC! CLAC!"), coi colori che si
-- mescolano. Quando si risolve ("RISOLTO!") i colori si mettono in ordine e ognuno spara il suo raggio
-- sul nemico (cerchio d'avviso del suo colore): rosso che brucia, verde che rallenta, giallo che
-- stordisce. Poi si rimescola ("ANCORA!") e rifa' tutto una seconda volta, piu' in fretta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local BLUE = Color3.fromRGB(40, 90, 220)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local AXES = { "y", "x", "z", "y", "x" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cols = { item.colors[1] or Color3.fromRGB(220, 40, 40), item.colors[2] or Color3.fromRGB(40, 180, 70), item.colors[3] or Color3.fromRGB(250, 220, 40) }
			local mix = { cols[1], cols[2], cols[3], WHITE, BLUE, ORANGE }
			dir = dir or S.dir(u)
			local center = S.ground(spot or (G.pos(u) + dir * 6)) + UP * 4
			local cubes, offs = {}, {}
			for i = 1, 8 do
				offs[i] = Vector3.new((i % 2 == 0) and 0.6 or -0.6, (i > 4) and 0.6 or -0.6, (((i - 1) % 4) < 2) and 0.6 or -0.6)
				cubes[i] = S.part({ size = Vector3.new(1.15, 1.15, 1.15), color = mix[(i % 6) + 1], life = 8 })
			end
			local axis, turn, layer = "y", 0, 0
			local scatter = false
			local function inLayer(o)
				if axis == "y" then
					return o.Y * layer > 0
				elseif axis == "x" then
					return o.X * layer > 0
				end
				return o.Z * layer > 0
			end
			local function rot(a)
				if axis == "y" then
					return CFrame.Angles(0, a, 0)
				elseif axis == "x" then
					return CFrame.Angles(a, 0, 0)
				end
				return CFrame.Angles(0, 0, a)
			end
			S.loop(function(dt, t)
				if scatter or not (S.alive(rec) and cubes[1].Parent) then
					return false
				end
				local base = CFrame.new(center + UP * math.sin(t * 2) * 0.3) * CFrame.Angles(0.5, t * 0.8, 0.3)
				for i = 1, 8 do
					local r = (layer ~= 0 and inLayer(offs[i])) and rot(turn) or CFrame.new()
					cubes[i].CFrame = base * r * CFrame.new(offs[i])
				end
				return true
			end, 8)
			S.show("spawn", center, { c = cols[1] })

			local function twist(n, speed, done)
				if n > #AXES or not S.alive(rec) then
					done()
					return
				end
				axis = AXES[n]
				layer = (n % 2 == 0) and -1 or 1
				S.anim(speed, function(a)
					turn = S.ease.inOut(a) * math.pi / 2
				end, function()
					-- fissa la rotazione e rimescola i colori
					local r = rot(math.pi / 2)
					for i = 1, 8 do
						if inLayer(offs[i]) then
							local p = (r * CFrame.new(offs[i])).Position
							offs[i] = Vector3.new(p.X > 0 and 0.6 or -0.6, p.Y > 0 and 0.6 or -0.6, p.Z > 0 and 0.6 or -0.6)
						end
						cubes[i].Color = mix[math.random(1, 6)]
					end
					layer, turn = 0, 0
					S.say(center + UP * 2, (n % 2 == 1) and "CLIC!" or "CLAC!", WHITE, 0.4)
					twist(n + 1, speed * 0.8, done)
				end)
			end

			local function fire(round)
				if not (S.alive(rec) and u.alive) then
					return
				end
				for i = 1, 8 do
					cubes[i].Color = cols[(i % 3) + 1]
				end
				S.show("label", center + UP * 3, { tx = "RISOLTO!", c = cols[3], size = 1.3 })
				S.show("sparkle", center, { c = cols[1], c2 = cols[3], n = 10, r = 2 })
				local t = S.enemy(u, 45)
				local p0 = S.ground(t and G.pos(t) or (center + dir * 12))
				local opts = {
					{ burn = 1.5 },
					{ slow = 1.8 },
					{ stun = 0.5 },
				}
				for j = 1, 3 do
					local p = p0 + Vector3.new(math.cos(j * 2.1), 0, math.sin(j * 2.1)) * ((j == 1) and 0 or 1)
					local wt = 0.6 + (j - 1) * 0.35
					S.warn(p, 2.6, wt, cols[j])
					G.after(wt, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("line", { big = true, c = cols[j], from = center, to = p + UP, w = 0.6 })
						S.fx("beamhit", { c = cols[j], pos = p + UP })
						local o = { knock = 12, fx = item.fx, bag = rec }
						for key, v in pairs(opts[j]) do
							o[key] = v
						end
						S.hit(u, p, 2.6, 4 * k, o)
					end, "cubo")
				end
				if round < 2 then
					G.after(1.8, function()
						if S.alive(rec) then
							S.say(center + UP * 2, "ANCORA!", cols[2], 0.8)
							twist(1, 0.22, function()
								fire(round + 1)
							end)
						end
					end, "cubo")
				else
					G.after(1.6, function()
						scatter = true
						for i = 1, 8 do
							if cubes[i].Parent then
								S.fly(cubes[i], cubes[i].Position, S.ground(center + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5))), 0.6, 3)
								S.fade(cubes[i], 0.9)
							end
						end
					end, "cubo")
				end
			end

			G.after(0.3, function()
				twist(1, 0.35, function()
					fire(1)
				end)
			end, "cubo")
		end,
	}
end
