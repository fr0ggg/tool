-- TELECINESI (stella C): ti porti le dita alle tempie ("MMMH...") e attorno alla testa girano anelli
-- viola. Sotto il nemico piu' vicino si accende un cerchio: viene sollevato e fluttua, avvolto da una luce
-- viola. Il secondo nemico (o, se non c'e', un masso che si stacca da terra) viene alzato anche lui; sotto
-- il primo si accende il cerchio d'urto e gli scagli addosso l'altro: "SBONK!". Il masso si sbriciola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(180, 90, 255)
	local STONE = Color3.fromRGB(130, 120, 130)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PURPLE)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		S.say(u.model, "MMMH...", c, 1)
		S.show("ring", u, { c = c, n = 3 })
		S.show("glyphs", u, { tx = "~", c = c, n = 5, mode = "orbit", dur = 2 })
		local list = G.targets(u.team, G.pos(u), 40)
		local A = list[1] and list[1].u
		local B = list[2] and list[2].u
		local rock
		local rockAt
		if A then
			S.warn(S.ground(G.pos(A)), 3, 0.7, c)
		end
		if not B then
			-- un masso si stacca da terra accanto al nemico (o davanti a te)
			local ref = A and G.pos(A) or (spot + dir * 4)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			rockAt = S.ground(ref + side * 8)
			rock = S.model(item, { height = 3 * sz })
			S.remove(rock, 4)
			S.place(rock, CFrame.new(rockAt - UP * 2))
			S.fx("uproot", { pos = rockAt, r = 3 })
		else
			S.warn(S.ground(G.pos(B)), 3, 0.7, c)
		end
		local function posB()
			if B then
				return G.pos(B)
			end
			if rock and rock.Parent then
				return S.cf(rock).Position
			end
			return rockAt
		end

		-- 1) li sollevi
		S.seq({
			{ 0.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local who = { A, B }
				for i = 1, 2 do
					local o = who[i]
					if o and o.alive then
						S.status(o, "lift", 1.6, 1, u)
						G.knock(o, UP * 40)
						S.show("tint", o, { c = c, dur = 1.6 })
						S.show("label", o, { tx = "?!", c = c, dur = 0.8 })
					end
				end
				if rock then
					local from = rockAt - UP * 2
					S.anim(1.2, function(a)
						if rock.Parent then
							S.place(rock, CFrame.new(from + UP * (6 * S.ease.out(a)) + Vector3.new(0, math.sin(a * 12) * 0.3, 0)) * CFrame.Angles(a * 2, a * 3, 0))
						end
					end)
				end
			end },
			-- 2) il cerchio d'urto a meta' strada
			{ 1.3, function()
				if not (S.alive(rec) and u.alive and A and A.alive) then
					return
				end
				-- il primo resta sospeso: e' li' che arriva l'altro (o il masso)
				local mid = S.ground(G.pos(A))
				S.warn(mid, 3.5, 0.6, c)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local pb = posB()
						S.anim(0.25, function(a, dt)
							if B and B.alive then
								G.pull(B, (mid - G.pos(B)) * math.min(1, dt * 8))
							end
							if rock and rock.Parent then
								S.place(rock, CFrame.new(pb:Lerp(mid + UP * 2, a)) * CFrame.Angles(a * 6, 0, 0))
							end
						end, function()
							if not u.alive then
								return
							end
							S.show("label", mid + UP * 4, { tx = "SBONK!", c = c })
							S.fx("pulse", { pos = mid + UP, r = 4, c = c })
							S.shake(mid, 1)
							S.hit(u, mid, 3.5, 12 * k, { knock = 45, stun = 0.6, fx = item.fx, bag = rec })
							if rock and rock.Parent then
								S.remove(rock)
								S.show("props", mid + UP * 2, { c = STONE, n = 8, mode = "cube" })
								S.fx("poof", { pos = mid, r = 3, c = STONE })
							end
						end)
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 4
			rec.expires = G.now() + 4
			spot = spot or S.front(u, 6)
			dir = dir or S.dir(u)
			S.seq({
				{ 0.1, function()
					if S.alive(rec) and u.alive then
						run(rec, spot, dir)
					end
				end },
			})
		end,
	}
end
