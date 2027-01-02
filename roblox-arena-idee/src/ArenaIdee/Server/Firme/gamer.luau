-- GAMER (stella E, lancio): ti scappa un urlo ("NOOO, LAG!") e lanci il controller tenendolo per il filo.
-- Il filo si srotola fino al nemico (cerchio d'avviso dove arrivera'): il controller lo colpisce in pieno,
-- poi VIBRA fortissimo ("BRRRZZ!") con un'onda che si allarga e intontisce chi c'e' vicino.
-- Alla fine lo tiri indietro per il filo e lo riprendi al volo: "GG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local NEON = Color3.fromRGB(90, 255, 120)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local neon = G.fxColor(item.fx, item.colors[2] or NEON)
			local pad = S.model(item, { height = 1.4 })
			local wire = S.part({ size = Vector3.new(0.15, 0.15, 1), color = item.colors[1] or BLACK, mat = "SmoothPlastic", life = 4 })
			local state = { mode = "hand", pos = nil, done = false }
			local function hand()
				if u.alive and u.root then
					return (u.root.CFrame * CFrame.new(1.2, 0.4, -1)).Position
				end
				return state.pos or spot
			end
			-- il filo segue sempre il controller; in mano il controller trema di rabbia
			S.loop(function(dt, t)
				if state.done or not pad.Parent or not S.alive(rec) then
					S.remove(pad)
					S.remove(wire)
					return false
				end
				local h = hand()
				local p = state.pos or h
				if state.mode == "hand" then
					p = h + Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * 0.3
				elseif state.mode == "buzz" then
					p = state.pos + Vector3.new(math.random() - 0.5, math.random() * 0.5, math.random() - 0.5) * 0.9
				end
				S.place(pad, CFrame.new(p) * CFrame.Angles(0, t * 6, 0))
				local len = (p - h).Magnitude
				if len > 0.3 and wire.Parent then
					wire.Size = Vector3.new(0.15, 0.15, len)
					wire.CFrame = CFrame.lookAt((p + h) / 2, p)
				end
				return true
			end, 4)
			S.say(u.model, "NOOO, LAG!", neon, 0.9)
			S.show("glyphs", u, { tx = "!?#", c = neon, n = 6, mode = "burst", dur = 0.6 })
			local tp
			S.seq({
				{ 0.25, function()
					if not (u.alive and S.alive(rec)) then
						return
					end
					local e = S.enemy(u, 40)
					tp = e and S.ground(G.pos(e)) or S.ground(spot + dir * 12)
					S.warn(tp, 3.5, 0.65, neon)
					local from = hand()
					state.mode = "fly"
					state.pos = from
					S.anim(0.65, function(a)
						state.pos = from:Lerp(tp + UP * 1.5, a) + UP * (6 * a * (1 - a))
					end)
				end },
				{ 0.9, function()
					if not (u.alive and S.alive(rec) and tp) then
						return
					end
					state.mode = "buzz"
					S.show("label", tp + UP * 4, { tx = "SBONK!", c = neon })
					S.hit(u, tp, 3.5, 7 * k, { knock = 15, fx = item.fx, bag = rec })
					S.warn(tp, 6, 0.6, neon)
					S.say(pad, "BRRRZZ!", neon, 0.8)
					S.show("ring", tp, { c = neon, r = 6, n = 2 })
				end },
				{ 1.5, function()
					if not (u.alive and S.alive(rec) and tp) then
						return
					end
					S.shake(tp, 1)
					S.show("glyphs", tp + UP * 2, { tx = "~", c = neon, n = 8, mode = "swirl", dur = 0.6 })
					S.hit(u, tp, 6, 4 * k, { knock = 8, stun = 0.7, slow = 1.5, fx = item.fx, bag = rec })
				end },
				{ 1.8, function()
					if not (pad.Parent and state.pos) then
						return
					end
					-- lo tiri indietro per il filo
					state.mode = "fly"
					local from = state.pos
					S.anim(0.45, function(a)
						state.pos = from:Lerp(hand(), S.ease.inOut(a))
					end, function()
						state.mode = "hand"
						state.pos = nil
						if u.alive then
							S.say(u.model, "GG!", neon, 0.8)
						end
					end)
				end },
				{ 3, function()
					state.done = true
				end },
			})
		end,
	}
end
