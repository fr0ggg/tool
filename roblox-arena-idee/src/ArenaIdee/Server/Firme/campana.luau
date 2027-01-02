-- CAMPANA (stella G, colpo dall'alto): sul nemico si accende un cerchio dorato e dal cielo scende una
-- campana di bronzo a bocca in giu' che gli si chiude sopra come un coperchio: "TRAPPOLA!". Da dentro
-- il batacchio suona DONG, DONG, DONG: ogni rintocco fa vibrare la campana e scuote chi e' intrappolato.
-- Poi il cerchio si allarga e "DOOONG!": la campana salta via e un'onda di suono stordisce tutti intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 190, 70)
	local BRONZE = Color3.fromRGB(190, 120, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = item.colors[1] or BRONZE
			local fxc = G.fxColor(item.fx, GOLD)
			local R = 9 * math.clamp(item.size or 1, 0.8, 1.4)
			local e, at, bell
			local function ok()
				return S.alive(rec) and u.alive and bell and bell.Parent
			end
			local function wobble(power)
				local base = CFrame.new(at)
				S.anim(0.35, function(a)
					if bell.Parent then
						S.place(bell, base * CFrame.Angles(math.sin(a * math.pi * 4) * power * (1 - a), 0, 0))
					end
				end)
			end
			S.seq({
				{ 0.2, function()
					e = S.enemy(u, 60)
					if not (e and S.alive(rec)) then
						return
					end
					at = S.ground(G.pos(e))
					S.warn(at, 4.5, 0.8, fxc)
					S.say(at + UP * 8, "DIN... DON...?", GOLD, 0.8)
					bell = S.model(item, { height = 7 })
					rec.bell = bell
					S.anim(0.8, function(a)
						if bell.Parent then
							S.place(bell, CFrame.new(at + UP * (40 * (1 - a * a))) * CFrame.Angles(0, a * 3, 0))
						end
					end)
				end },
				{ 1.0, function()
					if not ok() then
						return
					end
					S.place(bell, CFrame.new(at))
					S.shake(at, 1.5)
					S.fx("thud", { pos = at, r = 5 })
					S.show("label", at + UP * 9, { tx = "TRAPPOLA!", c = GOLD })
					local _, list = S.hit(u, at, 4.5, 8 * k, { knock = 0, stun = 1.8, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.8, 1, u)
					end
					S.warn(at, 4, 1.4, BRONZE)
				end },
				{ 2.3, function()
					if ok() then
						S.warn(at, R, 0.7, fxc)
						S.say(at + UP * 10, "ATTENZIONE AL BOTTO...", GOLD, 0.7)
					end
				end },
				{ 3.0, function()
					if not ok() then
						return
					end
					S.show("label", at + UP * 10, { tx = "DOOONG!", c = GOLD, size = 1.6 })
					S.show("ring", at, { c = GOLD, c2 = c, r = R, n = 4 })
					S.show("shake", at, { r = R + 10, size = 1.2 })
					local _, list = S.hit(u, at, R, 9 * k, { knock = 40, up = 15, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
					local from = S.cf(bell)
					S.anim(0.6, function(a)
						if bell.Parent then
							S.place(bell, from + UP * 25 * a)
						end
					end)
					S.fade(bell, 0.6)
				end },
			})
			-- tre rintocchi da dentro la campana
			for i = 1, 3 do
				G.after(1.5 + (i - 1) * 0.35, function()
					if not ok() then
						return
					end
					wobble(0.12)
					S.show("label", at + UP * (8 + i), { tx = "DONG!", c = GOLD, size = 0.7 + i * 0.15 })
					S.show("ring", at + UP * 2, { c = GOLD, r = 4, n = 1 })
					S.hit(u, at, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
				end, "campana dong " .. i)
			end
		end,
		onEnd = function(rec)
			if rec.bell and rec.bell.Parent then
				S.remove(rec.bell)
			end
		end,
	}
end
