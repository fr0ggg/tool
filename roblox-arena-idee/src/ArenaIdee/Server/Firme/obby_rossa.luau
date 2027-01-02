-- OBBY (stella D): sotto il nemico spunta un percorso a scacchi 3x3, blocchi rossi e piattaforme gialle che
-- saltellano. I blocchi rossi lampeggiano (avviso) e poi diventano "rosso che scotta": chi ci sta sopra
-- prende la scossa e viene rispedito di volo alla bandierina del CHECKPOINT con un "RIPROVA!".
-- Tre giri, e ogni volta il disegno degli scacchi cambia. Alla fine i blocchi sprofondano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 40)
	local YEL = Color3.fromRGB(255, 220, 40)
	local GAP = 4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 8
			rec.expires = G.now() + 8
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local red = cols[1] or RED
			local yel = cols[2] or YEL
			local c = G.fxColor(item.fx, red)
			dir = dir or S.dir(u)
			local tiles = {}
			local flag, cp

			local function wave(n)
				if not (S.alive(rec) and u and u.alive) then
					return
				end
				local t = S.enemy(u, 60)
				local center = S.ground(t and G.pos(t) or spot)
				if not cp then
					cp = S.ground(center + G.flatDir(G.pos(u), center) * 16)
					flag = S.prop("sign_held", "flag", { yel, red }, 4)
					S.place(flag, S.face(cp, dir))
					S.remove(flag, 7.6)
					S.say(cp + UP * 5, "CHECKPOINT", yel, 1.4)
				end
				S.say(center + UP * 5, n == 1 and "OBBY!" or "LIVELLO " .. n, yel, 0.8)
				local reds = {}
				local idx = 0
				for i = 0, 2 do
					for j = 0, 2 do
						idx = idx + 1
						local isRed = (i + j + n) % 2 == 1
						local pos = center + Vector3.new((i - 1) * GAP, 0, (j - 1) * GAP)
						local p = tiles[idx]
						if not p then
							p = S.part({ size = Vector3.new(3.6, 0.6, 3.6), color = yel, neon = true, life = 7.6 })
							tiles[idx] = p
						end
						p.Color = isRed and red or yel
						local base = pos
						local seed = idx
						-- i blocchi salgono da terra; i gialli poi saltellano, i rossi lampeggiano
						S.anim(1.9, function(a)
							if not p.Parent then
								return
							end
							local y = math.min(1, a * 6) * 0.9 - 0.6
							if isRed then
								p.Transparency = (a < 0.4 and math.floor(a * 30) % 2 == 0) and 0.6 or 0
							else
								y = y + math.abs(math.sin(a * 9 + seed)) * 0.8
							end
							p.CFrame = CFrame.new(base + UP * y)
						end)
						if isRed then
							reds[#reds + 1] = pos
							S.warn(pos, 1.9, 0.75, c)
						end
					end
				end
				S.seq({ { 0.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local seen = {}
					for r = 1, #reds do
						local list = S.targets(u.team, reds[r], 2)
						for q = 1, #list do
							local o = list[q].u
							if not seen[o] then
								seen[o] = true
								S.hitOne(u, o, 6 * k, { knock = 0, fx = item.fx, bag = rec })
								local d = cp - G.pos(o)
								G.knock(o, Vector3.new(d.X, 0, d.Z) * 1.8 + UP * 50)
								S.show("label", o, { tx = "RIPROVA!", c = red })
								S.fx("pop", { pos = reds[r] + UP, r = 2, c = red })
							end
						end
					end
				end } })
			end

			S.seq({
				{ 0.3, function()
					wave(1)
				end },
				{ 2.5, function()
					wave(2)
				end },
				{ 4.7, function()
					wave(3)
				end },
				{ 6.8, function()
					for i = 1, #tiles do
						local p = tiles[i]
						if p.Parent then
							local from = p.CFrame
							S.anim(0.5, function(a)
								if p.Parent then
									p.CFrame = from - UP * a * 1.2
								end
							end, function()
								S.remove(p)
							end)
						end
					end
					if flag and flag.Parent then
						S.fade(flag, 0.5)
					end
				end },
			})
		end,
	}
end
