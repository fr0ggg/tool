-- PENTOLA (stella E, arma): i BONG normali restano. Al primo colpo e poi ogni sesto, una pentola gigante
-- compare capovolta sopra il nemico (cerchio d'avviso) e gli suona tre volte in testa: "BONG! BONG! BONG!".
-- Ogni colpo rimbomba in anelli che si allargano e scuotono anche chi sta accanto. Al terzo BONG la pentola
-- gli resta calcata in testa: non vede piu' niente ("BUIO!") e cammina a casaccio finche' non se la toglie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local WAVE = Color3.fromRGB(255, 220, 120)

	local function ring(at, r)
		local p = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), cf = CFrame.new(at + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2), color = WAVE, neon = true, transp = 0.4, life = 0.6 })
		S.anim(0.5, function(a)
			if p.Parent then
				p.Size = Vector3.new(0.15, 1 + r * 2 * a, 1 + r * 2 * a)
				p.Transparency = 0.4 + 0.6 * a
			end
		end)
	end

	local function triple(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 14) or S.enemy(u, 30)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WAVE)
		item.ready = math.max(item.ready or 0, G.now() + 2.2)
		local at = S.ground(G.pos(foe))
		local H = 2.6 * math.clamp(item.size or 1, 0.8, 1.6)
		local pot = S.model(item, { height = H })
		S.remove(pot, 5)
		local top = at + UP * 9
		local function hang(y, tilt)
			if pot.Parent then
				S.place(pot, CFrame.new(at + UP * y) * CFrame.Angles(math.pi + tilt, 0, 0))
			end
		end
		hang(9, 0)
		S.say(top + UP * 2, "DONG?", STEEL, 0.6)
		S.warn(at, 3.5, 0.65, c)
		S.show("ring", at, { c = WAVE, r = 7, dur = 0.6 })
		for i = 1, 3 do
			local t0 = 0.65 + (i - 1) * 0.45
			S.seq({
				{ t0 - 0.2, function()
					S.anim(0.2, function(a)
						hang(9 - 3.5 * a * a, 0)
					end)
				end },
				{ t0, function()
					if not (u.alive and pot.Parent) then
						return
					end
					S.show("label", at + UP * (6 + i), { tx = "BONG!", c = WAVE, size = 0.7 + i * 0.15 })
					ring(at, 7)
					S.shake(at, 0.6)
					S.hit(u, at, 7, 1.5 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = w })
					local _, core = S.hit(u, at, 3.5, 4 * k, { knock = 2, fx = item.fx, bag = w })
					if i < 3 then
						S.anim(0.25, function(a)
							hang(5.5 + 3.5 * a, 0.2 * (1 - a))
						end)
					else
						-- la pentola resta in testa al primo colpito
						local o = core[1] and core[1].u
						if o and o.alive then
							S.status(o, "blind", 2.5, 1, u)
							S.status(o, "confuse", 1.8, 1, u)
							S.show("label", o, { tx = "BUIO!", c = Color3.fromRGB(60, 60, 70) })
							S.loop(function(dt, t)
								if t > 2.5 or not (o.alive and pot.Parent) then
									if pot.Parent then
										S.fade(pot, 0.4)
									end
									return false
								end
								S.place(pot, CFrame.new(G.pos(o) + UP * 2.2) * CFrame.Angles(math.pi + math.sin(t * 9) * 0.15, t * 2, 0))
								return true
							end, 3)
						else
							S.fade(pot, 0.5)
						end
					end
				end },
			})
		end
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return triple(ps, item, w)
		end,
	}
end
