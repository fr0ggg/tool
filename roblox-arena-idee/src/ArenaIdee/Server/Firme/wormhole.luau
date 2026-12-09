-- WORMHOLE (stella E, movimento): sotto i tuoi piedi si apre un buco viola che gira e un secondo buco
-- si apre davanti al nemico (si vedono entrambi, col cerchio di risucchio attorno all'uscita). Sprofondi
-- nel primo e risbuchi dal secondo con un risucchio: chi e' vicino all'uscita viene tirato verso il
-- centro... "SLURP!": chi ci finisce dentro fa il viaggio AL CONTRARIO e viene sputato fuori dal primo
-- buco, lontano, a gambe all'aria e confuso ("PLOP!"). Poi i due buchi si richiudono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 60, 230)
	local CYAN = Color3.fromRGB(80, 230, 255)

	local function hole(pos, c)
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = Color3.fromRGB(15, 5, 30), life = 3.4 })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.6, 0.6), color = c, neon = true, transp = 0.2, life = 3.4 })
		return { disc = disc, rim = rim, pos = pos, r = 0 }
	end
	local function draw(h, t)
		local r = h.r
		h.disc.Size = Vector3.new(0.2, r * 2, r * 2)
		h.disc.CFrame = CFrame.new(h.pos + UP * 0.12) * CFrame.Angles(0, t * 3, math.pi / 2)
		h.rim.Size = Vector3.new(0.15, r * 2 + 0.8, r * 2 + 0.8)
		h.rim.CFrame = CFrame.new(h.pos + UP * 0.08) * CFrame.Angles(0, -t * 5, math.pi / 2)
	end
	local function move(t, p)
		if t.isNpc then
			t.pos = S.ground(p)
		elseif t.root then
			t.root.CFrame = CFrame.new(S.ground(p) + UP * 3)
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or PURPLE)
			local c2 = item.colors[2] or CYAN
			local start = S.ground(G.pos(u))
			local a = hole(start, c)
			local b
			local size = 1
			S.loop(function(dt, t)
				if not S.alive(rec) or t > 3.3 then
					return false
				end
				a.r = 2.6 * size * math.min(1, t * 4)
				draw(a, t)
				if b then
					b.r = 3 * size * math.min(1, t * 4)
					draw(b, t)
				end
				return true
			end, 3.4)
			S.say(u.model, "CI VEDIAMO DI LA'!", c2, 0.9)
			S.show("glitch", u, { c = c, dur = 0.8 })
			S.seq({
				-- l'uscita: davanti al nemico, scelta dopo un attimo e segnata
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local exit = e and S.ground(G.pos(e) + G.flatDir(G.pos(e), start) * 4) or S.ground(start + dir * 35)
					b = hole(exit, c)
					S.warn(exit, 8, 1.45, c)
					S.fx("line", { from = start + UP * 0.3, to = exit + UP * 0.3, c = c2, w = 0.3 })
				end },
				-- sprofondi e risbuchi
				{ 0.9, function()
					if not (b and S.alive(rec) and u.alive and u.root) then
						return
					end
					S.fx("blink", { c = c, from = G.pos(u), to = b.pos + UP * 3 })
					u.root.CFrame = CFrame.lookAt(b.pos + UP * 3.5, b.pos + UP * 3.5 + G.flatDir(start, b.pos))
					S.flash(b.pos + UP * 2, c2, 6)
					S.fx("vortex", { pos = b.pos, r = 8, c = c, time = 0.9 })
					S.warn(b.pos, 3.5, 0.8, c)
					-- risucchio verso il centro dell'uscita
					S.anim(0.8, function(x, dt)
						local list = S.targets(u.team, b.pos, 9)
						for i = 1, #list do
							local o = list[i].u
							local d = Vector3.new(b.pos.X - G.pos(o).X, 0, b.pos.Z - G.pos(o).Z)
							if d.Magnitude > 0.6 then
								G.pull(o, d.Unit * math.min(d.Magnitude, 12 * (dt or 0.03)) + d.Unit:Cross(UP) * 4 * (dt or 0.03))
							end
						end
					end)
				end },
				-- SLURP: chi e' al centro torna indietro dal primo buco
				{ 1.7, function()
					if not (b and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", b.pos + UP * 4, { tx = "SLURP!", c = c })
					local n, list = S.hit(u, b.pos, 3.5, 8 * k, { knock = 5, fx = item.fx, bag = rec })
					local inside = {}
					for i = 1, #list do
						inside[list[i].u] = true
					end
					-- chi era solo vicino viene sbalzato via dal risucchio che si chiude
					S.hit(u, b.pos, 8, 3 * k, { knock = 35, fx = item.fx, bag = rec, skip = inside })
					for i = 1, #list do
						local o = list[i].u
						if o.alive then
							move(o, start + G.flatDir(b.pos, start) * 2)
							G.knock(o, G.flatDir(b.pos, start) * 30 + UP * 45)
							S.status(o, "confuse", 1.2, 1, u)
							S.say(start + UP * 4, "PLOP!", c2, 0.9)
							S.fx("poof", { pos = start + UP, r = 3, c = c })
						end
					end
				end },
				-- i buchi si richiudono
				{ 2.4, function()
					S.anim(0.6, function(x)
						size = 1 - x
					end)
				end },
			})
		end,
	}
end
