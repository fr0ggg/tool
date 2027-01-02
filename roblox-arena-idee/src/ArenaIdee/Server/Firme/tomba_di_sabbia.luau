-- TOMBA DI SABBIA (stella M, strike): la sabbia gira a imbuto e trascina tutti al centro, come sempre. Poi dal
-- cielo piovono goccioloni di sabbia bagnata, "PLOP! PLOP! PLOP!", che si impilano attorno al nemico in sei
-- torrette a goccia: un CASTELLO DI GOCCE con lui chiuso in mezzo, e in cima spunta una bandierina: "IL MIO
-- CASTELLO!". Arriva una folata, "FIUUU...", la bandierina sventola e tutto il castello crolla in fuori: "CRUMBLE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(215, 180, 115)
	local WET = Color3.fromRGB(170, 135, 80)
	local FLAG = Color3.fromRGB(240, 70, 80)
	local NT = 6
	local NB = 3
	local R = 3.4

	local function castle(rec, u, P)
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or SAND
		local cW = item.colors[2] or WET
		local c = G.fxColor(item.fx, cW)
		local L = 2.6
		local blobs = {}
		S.warn(P, R + 0.6, 0.85, c)
		S.say(P + UP * 8, "PLOP! PLOP! PLOP!", cS, 0.8)
		for j = 1, NB do
			for i = 1, NT do
				G.after((j - 1) * 0.25 + i * 0.03, function()
					if not S.alive(rec) then
						return
					end
					local a = (i / NT) * math.pi * 2
					local base = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
					local sz = 2.2 - (j - 1) * 0.55
					local to = base + UP * (0.8 + (j - 1) * 1.5)
					local b = S.part({ shape = "Ball", size = Vector3.new(sz, sz * 0.8, sz), color = (j % 2 == 1) and cS or cW, mat = "Sand", life = L })
					blobs[#blobs + 1] = b
					S.fly(b, to + UP * 14, to, 0.2, 0)
				end, "tomba di sabbia goccia")
			end
		end
		local flag, pole
		S.seq({
			{ 0.85, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local T = P + Vector3.new(R, 0, 0)
				pole = S.part({ size = Vector3.new(0.15, 2.4, 0.15), cf = CFrame.new(T + UP * 5.2), color = Color3.fromRGB(240, 230, 200), life = L - 0.8 })
				flag = S.part({ size = Vector3.new(0.08, 0.8, 1.3), cf = CFrame.new(T + UP * 6 + Vector3.new(0, 0, 0.65)), color = FLAG, life = L - 0.8 })
				S.say(T + UP * 8, "IL MIO CASTELLO!", FLAG, 0.7)
				S.show("label", P + UP * 6, { tx = "CHIUSO DENTRO!", c = cS, size = 1 })
				S.hit(u, P, R + 0.6, 4 * k, { knock = 0, stun = 0.9, slow = 2, fx = item.fx, bag = rec })
			end },
			{ 1.1, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "FIUUU...", c = Color3.fromRGB(230, 240, 255), size = 0.9 })
				S.warn(P, R + 1.5, 0.65, c)
				if flag and flag.Parent then
					local base = flag.CFrame
					S.anim(0.6, function(a)
						if flag.Parent then
							flag.CFrame = base * CFrame.Angles(0, math.sin(a * 30) * 0.5, 0)
						end
					end)
				end
			end },
			{ 1.75, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CRUMBLE!", c = cW, size = 1.4 })
				S.fx("poof", { c = cS, pos = P + UP, r = R + 1.5 })
				S.show("smoke", P + UP, { c = cS, n = 6 })
				S.hit(u, P, R + 1.5, 7 * k, { knock = 26, up = 12, fx = item.fx, bag = rec })
				for i = 1, #blobs do
					local b = blobs[i]
					if b.Parent then
						local out = G.flatDir(P, b.Position)
						S.fly(b, b.Position, S.ground(b.Position + out * 4) + UP * 0.3, 0.35, 1.5)
						S.fade(b, 0.6)
					end
				end
				if pole then
					S.fade(pole, 0.3)
				end
				if flag then
					S.fade(flag, 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				-- il risucchio normale proprio sul nemico
				S.base(u, rec.item, { pos = P }, rec.ps)
				G.after(0.6, function()
					if S.alive(rec) and u.alive then
						castle(rec, u, P)
					end
				end, "tomba di sabbia")
			end, "tomba di sabbia mira")
		end,
	}
end
