-- PULIRE (stella R, buff): la bella lavata che toglie veleni e malanni e ridà vita resta. In piu' arriva
-- una SCOPA gigante a fare le pulizie proprio dove sta il nemico, e come a casa gli grida: "ALZA I PIEDI!".
-- Passa la scopata (il cerchio avvisa) e lui fa un saltello per forza; "ANCORA! ALZA I PIEDI!", e un altro.
-- Poi la scopa ammucchia tutta la polvere, prende la rincorsa e "TUTTO FUORI!": una scopata enorme spazza
-- via il mucchio e lui insieme: "SPAZZATO VIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRAW = Color3.fromRGB(225, 190, 95)
	local STICK = Color3.fromRGB(150, 100, 60)
	local DUST = Color3.fromRGB(185, 180, 175)
	local SHINE = Color3.fromRGB(255, 255, 255)

	local function sweep(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(120, 200, 255)
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local stick = S.part({ size = Vector3.new(0.35, 7, 0.35), color = STICK, mat = "Wood", life = L })
		local band = S.part({ size = Vector3.new(3.8, 0.4, 1), color = cA, life = L })
		local head = S.part({ size = Vector3.new(3.6, 1.3, 0.8), color = STRAW, mat = "Fabric", life = L })
		local pile = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = DUST, mat = "Fabric", transp = 1, life = L })
		local st = { x = -5, lean = 0.6 }
		S.loop(function()
			if not head.Parent then
				return false
			end
			local Bp = P + d * st.x + UP * 0.65
			local upv = (UP * math.cos(st.lean) - d * math.sin(st.lean)).Unit
			local R = CFrame.fromMatrix(Bp, side, upv)
			head.CFrame = R
			band.CFrame = R * CFrame.new(0, 0.8, 0)
			stick.CFrame = R * CFrame.new(0, 4.3, 0)
			return true
		end, L)
		S.show("smoke", P + d * -5 + UP, { c = DUST, n = 4 })
		-- una scopata: la scopa corre lungo d e a meta' strada passa sotto i piedi del nemico
		local function stroke(from, to, t, word, dmg, opts, size)
			local done = false
			S.anim(t, function(a)
				st.x = from + (to - from) * a
				st.lean = 0.6 - 0.35 * math.sin(a * math.pi)
				if not done and st.x >= -1 then
					done = true
					if u.alive then
						S.show("label", P + UP * 5, { tx = word, c = cA, size = size })
						S.show("smoke", P + UP * 0.6, { c = DUST, n = 5 + math.floor(size * 3), r = 2.5 })
						S.hit(u, P - d * 1.5, 3.6, dmg, opts)
					end
				end
			end)
		end
		local function back(to, t)
			local from = st.x
			S.anim(t, function(a)
				st.x = from + (to - from) * S.ease.inOut(a)
			end)
		end
		S.say(P + UP * 6, "ALZA I PIEDI!", cA, 0.7)
		S.warn(P, 3.6, 0.7, c)
		S.seq({
			{ 0.7, function()
				stroke(-5, 3.5, 0.3, "SWISH!", 3 * k, { knock = 4, up = 22, fx = item.fx, bag = bag }, 0.8)
			end },
			{ 1.05, function()
				back(-5, 0.35)
				S.say(P + UP * 6, "ANCORA! ALZA I PIEDI!", cA, 0.6)
				S.warn(P, 3.6, 0.65, c)
			end },
			{ 1.7, function()
				stroke(-5, 3.5, 0.28, "SWISH! SWISH!", 3 * k, { knock = 4, up = 22, fx = item.fx, bag = bag }, 1)
			end },
			{ 2.05, function()
				-- ammucchia la polvere davanti al nemico e prende la rincorsa
				back(-7, 0.4)
				pile.Transparency = 0
				S.anim(0.4, function(a)
					local r = 0.2 + 2.6 * a
					pile.Size = Vector3.new(r, r * 0.7, r)
					pile.CFrame = CFrame.new(P - d * 2 + UP * (r * 0.3))
				end)
				S.say(P + UP * 6, "E ORA... TUTTO FUORI!", cA, 0.7)
				S.warn(P, 4, 0.75, c)
			end },
			{ 2.8, function()
				if not u.alive then
					return
				end
				stroke(-7, 9, 0.4, "SPAZZATO VIA!", 8 * k, { knock = 30, up = 8, fx = item.fx, bag = bag }, 1.3)
				local p0 = pile.Position
				S.fly(pile, p0, P + d * 12 + UP * 1, 0.4, 2, function()
					S.fade(pile, 0.2)
				end)
				G.after(0.2, function()
					S.show("sparkle", P + UP * 2, { c = SHINE, n = 8 })
				end, "pulire luccichio")
			end },
			{ 3.4, function()
				S.fade(stick, 0.3)
				S.fade(band, 0.3)
				S.fade(head, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				sweep(ps, item)
			end, "pulire")
		end,
	}
end
